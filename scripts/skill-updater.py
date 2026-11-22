#!/usr/bin/env python3
"""Check and safely synchronize the vendored CamSkills upstream skill files.

No remote scripts are executed. Own skills and curated forks are never overwritten.
"""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "scripts/skill-updater-sources.json"
LOCK = ROOT / "scripts/skill-updater.lock.json"


class SyncError(Exception):
    pass


def git(repo: Path, *args: str, timeout: int = 90) -> bytes:
    proc = subprocess.run(
        ["git", "-C", str(repo), *args], capture_output=True, timeout=timeout
    )
    if proc.returncode:
        raise SyncError(f"git {' '.join(args)}: {proc.stderr.decode(errors='replace')[:350]}")
    return proc.stdout


def git_has(repo: Path, revision: str) -> bool:
    return subprocess.run(
        ["git", "-C", str(repo), "cat-file", "-e", revision + "^{commit}"],
        capture_output=True,
    ).returncode == 0


def repo_at(cache: Path, source: dict, offline: bool, baseline: str) -> tuple[Path, str]:
    target = cache / source.get("cacheName", source["id"])
    expected_url = source["url"].removesuffix(".git")
    if not target.exists():
        if offline:
            raise SyncError(f"{source['id']}: offline cache missing: {target}")
        cache.mkdir(parents=True, exist_ok=True)
        proc = subprocess.run(
            ["git", "clone", "--quiet", "--filter=blob:none", "--no-checkout",
             source["url"], str(target)], capture_output=True, timeout=120
        )
        if proc.returncode:
            raise SyncError(f"{source['id']}: clone failed: {proc.stderr.decode(errors='replace')[:350]}")
    actual_url = git(target, "remote", "get-url", "origin").decode().strip().removesuffix(".git")
    if actual_url != expected_url:
        raise SyncError(f"{source['id']}: cached origin differs from manifest (refusing intake)")
    if not offline:
        git(target, "fetch", "--quiet", "origin", timeout=120)
    head = git(target, "rev-parse", "origin/HEAD").decode().strip()
    if not re.fullmatch(r"[0-9a-f]{40}", head):
        raise SyncError(f"{source['id']}: invalid fetched head")
    if not git_has(target, baseline):
        if offline:
            raise SyncError(f"{source['id']}: pinned baseline {baseline[:9]} unavailable offline")
        git(target, "fetch", "--quiet", "origin", baseline, timeout=120)
        if not git_has(target, baseline):
            raise SyncError(f"{source['id']}: cannot recover pinned baseline")
    return target, head


def tree_paths(repo: Path, revision: str, prefix: str) -> dict[str, str]:
    args = ["ls-tree", "-r", revision]
    if prefix:
        args += ["--", prefix]
    rows = git(repo, *args).decode(errors="replace").splitlines()
    result = {}
    for row in rows:
        info, path = row.split("\t", 1)
        mode, kind, _ = info.split()
        if kind == "blob":
            result[path] = mode
    return result


def content(repo: Path, revision: str, path: str) -> bytes:
    return git(repo, "show", f"{revision}:{path}")


def desc_prefixed(data: bytes, prefix: bytes) -> bytes:
    updated, count = re.subn(
        rb"(?m)^(description:\s*)(\"?)",
        lambda m: m.group(1) + m.group(2) + prefix,
        data, count=1,
    )
    if count != 1:
        raise SyncError("Expo skill lacks description frontmatter")
    return updated


def merge_text(local: bytes, base: bytes, remote: bytes) -> bytes | None:
    if b"\0" in local or b"\0" in base or b"\0" in remote:
        return None
    with tempfile.TemporaryDirectory(prefix="camskills-merge-") as temp:
        files = []
        for name, value in (("local", local), ("base", base), ("remote", remote)):
            path = Path(temp) / name
            path.write_bytes(value)
            files.append(str(path))
        proc = subprocess.run(["git", "merge-file", "-p", *files], capture_output=True)
        return proc.stdout if proc.returncode == 0 else None


def safe_target(root: Path, relative: Path) -> Path:
    if relative.is_absolute() or ".." in relative.parts:
        raise SyncError(f"unsafe target path: {relative}")
    dest = root / relative
    if dest.is_symlink() or not dest.resolve().is_relative_to(root.resolve()):
        raise SyncError(f"unsafe destination/symlink: {dest}")
    return dest


def is_installed(root: Path, base: Path, rel: Path) -> bool:
    """Existing skill directories only; upstream cannot silently expand the catalogue."""
    if (root / base / "SKILL.md").is_file():
        return True
    return bool(rel.parts) and (root / base / rel.parts[0] / "SKILL.md").is_file()


def planned_actions(root: Path, repo: Path, source: dict,
                    old_sha: str, new_sha: str) -> tuple[list, list[str]]:
    actions, problems = [], []
    if old_sha == new_sha:
        return actions, problems
    for mapping in source["mappings"]:
        src = mapping["from"].strip("/")
        src_prefix = "" if src == "." else src + "/"
        dst_root = Path(mapping["to"])
        old_paths = tree_paths(repo, old_sha, src)
        new_paths = tree_paths(repo, new_sha, src)
        for name in sorted(set(old_paths) | set(new_paths)):
            if src_prefix and not name.startswith(src_prefix):
                continue
            rel_str = name[len(src_prefix):]
            if not rel_str:
                continue
            includes = mapping.get("include")
            if includes and not any(rel_str == p or rel_str.startswith(p)
                                    for p in includes):
                continue
            if rel_str in mapping.get("exclude", []):
                continue
            rel = Path(rel_str)
            if rel.is_absolute() or ".." in rel.parts:
                problems.append(f"unsafe upstream path: {name}")
                continue
            if not is_installed(root, dst_root, rel):
                continue
            try:
                dest = safe_target(root, dst_root / rel)
            except SyncError as exc:
                problems.append(str(exc))
                continue
            old_exists = name in old_paths
            new_exists = name in new_paths
            if not new_exists and old_exists:
                prev = content(repo, old_sha, name)
                if dest.is_file():
                    if dest.read_bytes() == prev:
                        actions.append(("delete", dest, None, None))
                    else:
                        problems.append(f"upstream removed locally customized {dest}")
                continue
            if not new_exists:
                continue
            if new_paths[name] not in ("100644", "100755"):
                problems.append(f"upstream non-regular file rejected: {name}")
                continue
            new = content(repo, new_sha, name)
            if not old_exists:
                if not dest.exists():
                    actions.append(("add", dest, new, 0o755 if new_paths[name] == "100755" else 0o644))
                elif dest.read_bytes() != new:
                    problems.append(f"upstream added path already owned locally: {dest}")
                continue
            old = content(repo, old_sha, name)
            if old == new or not dest.exists():
                # A missing local file may be a deliberate curation exclusion.
                continue
            local = dest.read_bytes()
            if local == new:
                continue
            if local == old:
                result = new
            else:
                result = None
                if source["id"] == "expo" and rel.name == "SKILL.md":
                    prefix = (source["descriptionPrefix"]["eas"] if rel.parts[0].startswith("eas-")
                              else source["descriptionPrefix"]["default"]).encode()
                    if local == desc_prefixed(old, prefix):
                        result = desc_prefixed(new, prefix)
                if result is None:
                    result = merge_text(local, old, new)
                if result is None:
                    problems.append(f"three-way merge needs manual review: {dest}")
                    continue
            if result != local:
                actions.append(("update", dest, result, stat.S_IMODE(dest.stat().st_mode)))
    return actions, problems


def write_atomic(path: Path, data: bytes, mode: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(prefix=".camskills-sync-", dir=path.parent,
                                     delete=False) as output:
        output.write(data)
        temp = Path(output.name)
    try:
        os.chmod(temp, mode)
        os.replace(temp, path)
    finally:
        temp.unlink(missing_ok=True)


def write_json(path: Path, data: dict) -> None:
    write_atomic(path, (json.dumps(data, indent=2, sort_keys=True) + "\n").encode(), 0o644)


def backup_actions(root: Path, actions: list, base: Path) -> Path | None:
    if not actions:
        return None
    timestamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    target = base / timestamp
    if target.exists():
        raise SyncError(f"backup already exists: {target}")
    skill_dirs = set()
    for _, path, _, _ in actions:
        relative = path.relative_to(root)
        parts = relative.parts
        if len(parts) < 3 or parts[0] != "skills":
            raise SyncError(f"target not in skill: {path}")
        skill_dirs.add(root.joinpath(*parts[:3]))
    for folder in sorted(skill_dirs):
        if folder.is_dir():
            shutil.copytree(folder, target / folder.relative_to(root), symlinks=True)
    return target


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", nargs="?", default="check",
                        choices=("check", "sync", "review", "reviewed"))
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--manifest", type=Path, default=MANIFEST)
    parser.add_argument("--lock", type=Path, default=LOCK)
    parser.add_argument("--cache-dir", type=Path,
                        default=Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "camskills/upstreams")
    parser.add_argument("--offline", action="store_true", help="Use cached origin/HEAD refs")
    parser.add_argument("--dry-run", action="store_true", help="Preview sync without writing")
    parser.add_argument("--source", help="Limit check/sync or select fork for review/reviewed")
    parser.add_argument("--revision", help="For reviewed: exact reviewed upstream SHA")
    parser.add_argument("--confirm", action="store_true", help="Confirm manual fork review is complete")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    root = args.root.resolve()
    manifest = json.loads(args.manifest.read_text())
    lock = json.loads(args.lock.read_text())
    if manifest.get("schema") != 1 or lock.get("schema") != 1:
        raise SyncError("unsupported manifest or lock schema")
    sources = manifest["sources"]
    if len({source["id"] for source in sources}) != len(sources):
        raise SyncError("duplicate source IDs")
    selected = [s for s in sources if s["id"] == args.source] if args.source else sources
    if not selected:
        raise SyncError(f"unknown source: {args.source}")
    if args.command in ("review", "reviewed"):
        if len(selected) != 1 or selected[0]["mode"] != "review":
            raise SyncError("review/reviewed requires --source naming a curated fork")
    if args.command == "reviewed":
        if not args.confirm or not re.fullmatch(r"[0-9a-f]{40}", args.revision or ""):
            raise SyncError("reviewed requires --revision <40-char SHA> --confirm")
    all_actions, problems, pending, new_lock = [], [], [], dict(lock)
    new_lock["revisions"] = dict(lock["revisions"])
    for source in selected:
        old_sha = lock["revisions"].get(source["id"])
        if not old_sha or not re.fullmatch(r"[0-9a-f]{40}", old_sha):
            raise SyncError(f"{source['id']}: no pinned baseline; refusing blind sync")
        repo, head = repo_at(args.cache_dir, source, args.offline, old_sha)
        if args.command == "review":
            print(f"Fork {source['id']}: {old_sha} -> {head}")
            for mapping in source["mappings"]:
                prefix = mapping["from"].strip("/")
                changed = git(repo, "diff", "--name-status", old_sha, head,
                              "--", prefix).decode().strip()
                print(changed or "No upstream files changed in mapped skill.")
            print("Review local adaptations and related forks:", ", ".join(source.get("alsoReview", [])) or "none")
            print("Do not run 'reviewed' until the fork and its documentation are reconciled and tested.")
            continue
        if args.command == "reviewed":
            if head != args.revision:
                raise SyncError(f"{source['id']}: remote head differs from reviewed revision")
            new_lock["revisions"][source["id"]] = head
            continue
        if head == old_sha:
            print(f"[current] {source['id']} {head[:9]}")
            continue
        if source["mode"] == "review":
            pending.append(f"{source['id']} {old_sha[:9]} -> {head[:9]}")
            print(f"[review]  {pending[-1]} (fork; no automatic writes)")
            continue
        actions, errors = planned_actions(root, repo, source, old_sha, head)
        all_actions.extend(actions)
        problems.extend(errors)
        new_lock["revisions"][source["id"]] = head
        print(f"[update]  {source['id']} {old_sha[:9]} -> {head[:9]} ({len(actions)} file operations)")
    if problems:
        for issue in problems:
            print(f"[blocked] {issue}", file=sys.stderr)
        print("No files changed; resolve conflicts and retry.", file=sys.stderr)
        return 2
    if args.command == "review":
        return 0
    if args.command == "check":
        print(f"Preview: {len(all_actions)} file operations; {len(pending)} forks need review.")
        return 0
    if args.command == "sync":
        if args.dry_run:
            print(f"Dry run: {len(all_actions)} operations; zero repository writes.")
            return 0
        backup = backup_actions(root, all_actions,
                                Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local/state")) / "camskills/upstream-backups")
        for op, path, data, mode in all_actions:
            if op == "delete":
                path.unlink()
            else:
                write_atomic(path, data, mode)
        write_json(args.lock, new_lock)
        print(f"Applied {len(all_actions)} operations. Backup: {backup or 'not needed'}")
        if pending:
            print(f"Forks pending manual intake: {', '.join(pending)}")
    else:
        write_json(args.lock, new_lock)
        print(f"Recorded reviewed revision for {args.source}: {args.revision}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (SyncError, subprocess.TimeoutExpired, OSError, ValueError, KeyError) as exc:
        print(f"skill-updater: {exc}", file=sys.stderr)
        sys.exit(2)
