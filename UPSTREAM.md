# Upstream Tracking

| Skill | Origin | Type | Upstream | Update |
|-------|--------|------|----------|--------|
| context7-mcp | Context7 (Upstash) | third-party (local workflow) | `@upstash/context7-mcp` (npm) | MCP remoto: revisar flujo de consulta; sin paquete local que actualizar |
| cam-route | caml07 | own | — | editar directamente; revisar junto con `ai-native-workflow` y su tabla de rutas |
| skill-updater | caml07 | own | — | mantener `scripts/skill-updater.py`, fuentes y lock; actualizar forks solo por revisión |
| ai-native-workflow | caml07 | own | — | editar directamente; mantener los gates de verificación y revisión proporcional |
| doc-system | psistema/caml07 | own | — | edición directa |
| eas-app-stores | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-app-stores -g -y` |
| eas-hosting | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-hosting -g -y` |
| eas-observe | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-observe -g -y` |
| eas-simulator | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-simulator -g -y` |
| eas-update | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-update -g -y` |
| eas-update-insights | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-update-insights -g -y` |
| eas-workflows | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill eas-workflows -g -y` |
| emil-design-eng | psistema/caml07 (basado en Emil Kowalski) | own | — | edición directa |
| expo-animation | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-animation -g -y` |
| expo-data-fetching | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-data-fetching -g -y` |
| expo-design-system | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-design-system -g -y` |
| expo-dev-client | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-dev-client -g -y` |
| expo-dom | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-dom -g -y` |
| expo-app-clip | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-app-clip -g -y` |
| expo-brownfield | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-brownfield -g -y` |
| expo-examples | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-examples -g -y` |
| expo-module | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-module -g -y` |
| expo-migrate-module | expo | third-party | `expo/skills` @ `plugins/expo-experiments/skills/expo-migrate-module` | copiar upstream |
| expo-native-ui | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-native-ui -g -y` |
| expo-overview | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-overview -g -y` |
| expo-project-structure | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-project-structure -g -y` |
| expo-router | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-router -g -y` |
| expo-skill-feedback | expo (retirada upstream) | third-party (legacy) | `expo/skills` | conservar adapter local; feedback via `@expo/agent-cli` |
| expo-tailwind-setup | expo (retirada upstream) | third-party (legacy) | `expo/skills` | mantener; ya no existe upstream |
| expo-ui | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-ui -g -y` |
| expo-upgrade | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-upgrade -g -y` |
| expo-web-to-native | expo | third-party | `expo/skills` | `npx skills add expo/skills --skill expo-web-to-native -g -y` |
| find-skills | vercel-labs (skills.sh) | third-party | `vercel-labs/skills` | `npx skills add vercel-labs/skills --skill find-skills --agent opencode --copy -y` |
| fix-debug | psistema/caml07 | own | — | edición directa |
| humanizer | blader | third-party | `blader/humanizer` | `npx skills add blader/humanizer --skill humanizer --agent opencode --copy -y` |
| impeccable | pbakaus/impeccable (fork con adaptaciones opencode) | fork | `pbakaus/impeccable` @ `plugin/skills/impeccable` | Copiar upstream + re-aplicar: `AskUserQuestion`→`` `question` `` / pregunta estructurada y `agents/openai.yaml` |
| impeccable-rn | Fork curado RN/Expo por psistema/caml07 | fork | `pbakaus/impeccable` @ `plugin/skills/impeccable` | Intake manual; ver `skills/mobile/impeccable-rn/FORK.md` |
| junior-to-senior | juliusbrussee (skills.sh) | third-party | `juliusbrussee/skills` | `npx skills add juliusbrussee/skills --skill junior-to-senior --agent opencode --copy -y` |
| mattpocock/* | mattpocock | third-party (una legacy) | `mattpocock/skills` (`skills/engineering/` + `skills/productivity/`, sin `in-progress/`) | sincronizar todas las carpetas estables locales; conservar `resolving-merge-conflicts` (retirada) |
| mobile-app-ui-design | ceorkm | third-party | `ceorkm/mobile-app-ui-design` | `npx skills add https://github.com/ceorkm/mobile-app-ui-design` |
| no-commit-secrets | psistema/caml07 | own | — | edición directa |
| no-use-effect | psistema/caml07 | own | — | edición directa |
| notification | psistema/caml07 | own | — | edición directa |
| academic-notes | psistema/caml07 | own | — | edición directa |
| notes-vault | psistema/caml07 | own | — | edición directa |
| osf-vault | psistema/caml07 | own | — | edición directa |
| pstack/* | Lauren Tan / Cursor, port de Michael Denyer | third-party (skills-only) | `michael-denyer/pstack-claude` @ `6ebb13a` (`plugins/pstack/skills`) | Sincronizar con skill-updater; conservar notices/licencias, no instalar hooks globales, no reemplazar `tdd` ni `teach` |
| opencode-skill-creator | antongulin | plugin | npm `opencode-skill-creator` | checkout en `~/Projects/opencode-skill-creator`; actualizar paquete en `plugins` |
| ponytail/* | DietrichGebert | third-party (skills-only) | `DietrichGebert/ponytail` @ `5cc6136` | Actualizar con skill-updater; preservar adaptaciones portables y licencia MIT. No instalar el plugin npm. |
| skill-creator | psistema/caml07 | own | — | edición directa |
| tanstack-query | psistema/caml07 | own | — | edición directa |
| test-first | psistema/caml07 | own | — | edición directa |
| vercel-react-native-skills | vercel-labs | third-party | `vercel-labs/agent-skills` | `npx skills add https://github.com/vercel-labs/agent-skills --skill vercel-react-native-skills -g -y` |
| security-audit | Cloudflare | third-party | `cloudflare/security-audit-skill` | `npx skills update security-audit -g -y` |

**Legend:**
- `own` — skill original, sin upstream externo
- `third-party` — skill obtenido de una fuente externa
- `third-party (legacy)` — depende de una fuente externa que ya no publica la skill; se conserva localmente
- `fork` — fork/modificación propia de un skill de terceros
- `plugin` — plugin npm, no un skill

## Last Upstream Audit

Reviewed 2026-09-16:

- `expo/skills` at `39708666ce7014def1f8e34f3d8c93e8d3f588bb`:
  - 12 skills changed and were re-synced: eas-app-stores, eas-simulator,
    expo-animation, expo-brownfield, expo-data-fetching, expo-design-system,
    expo-native-ui, expo-overview, expo-router, expo-upgrade, expo-web-to-native,
    and the new `eas-update`.
  - `expo-migrate-module` and `expo-tailwind-setup` were removed upstream and are
    kept as legacy.
- `security-audit` at `c1c8a8c1471069fb0e188eeaff69b8e8db6564a8` was fully
  re-synced (the local tree had drifted; upstream now ships more coverage files
  and validation scripts).
- `impeccable` at `f2c7051853848826aac2f4646581d62a732155ad` (v4.3.1) was
  re-synced as a fork. The sync drops the bundled playbook resources that moved
  upstream (interaction-design.md, codex.md, brand.md, product.md, and the old
  `scripts/*` standalone bin), and reapplies the OpenCode adaptations:
  `AskUserQuestion` → `question`-style structured prompt, `<skill-base-dir>`,
  `agents/openai.yaml`, and the `agents/*.toml` sub-agent files (which upstream
  now ships as `.md` outside the skill dir).
- `impeccable-rn` re-reviewed against the same upstream commit; only the
  touch-gesture audit criterion was imported. See `FORK.md`.
- `file:///`-relative symlinks on a source tree now expose all Codex-portable
  skills under `codex/.agents/skills`; `context7-mcp`, `fix-debug`, and
  `expo-skill-feedback` carry a Codex overlay, and `skill-creator` is excluded
  because Codex ships its own.
- `@upstash/context7-mcp` latest is `4.1.1`; `opencode-skill-creator` latest is
  `0.2.25`; `@dietrichgebert/ponytail` latest is `4.10.0`. This repository
  vendors only workflows/instructions, not installed plugin versions.

Additional sync 2026-09-24:

- Added the missing `grilling` primitive from `mattpocock/skills`
  (`skills/productivity/grilling/`) at upstream commit
  `c55ee46073ed923f86ce59a5eb3b6d895095d1b7`. This resolves the dependency
  used by `grill-with-docs`, `triage`, `wayfinder`, and
  `improve-codebase-architecture`.

Additional sync 2026-09-26:

- Audited tracked third-party skills against current upstream heads.
- `pbakaus/impeccable` at `9d715cc` (v4.4.0) was re-synced into the curated
  OpenCode/Codex-compatible fork, preserving `<skill-base-dir>`, structured-question
  wording, and local `agents/` adapters. New upstream component-review and region-map
  references are included.
- `expo/skills` at `efa52f0` changed `eas-simulator`; the three changed files were
  re-synced. `expo-skill-feedback` still differs only by the intentional portable
  skill-root adaptation. All other tracked Expo skills match upstream; removed
  `expo-migrate-module` and `expo-tailwind-setup` remain local legacy copies.
- `impeccable-rn` was reviewed through `9d715cc`; no RN-relevant changes were
  imported because the 4.4.0 delta is comp/browser tooling.
- `mattpocock/skills` (`c55ee46`), `vercel-labs/agent-skills` (`063bee9`),
  `vercel-labs/skills` (`7407f38`), `blader/humanizer` (`9862685`),
  `juliusbrussee/skills` (`8470b26`), `cloudflare/security-audit-skill`
  (`c1c8a8c`), and `ceorkm/mobile-app-ui-design` (`4c67a0e`) match the vendored
  skill content currently tracked here.
- `opencode-skill-creator` checkout is current; published versions checked remain
  `opencode-skill-creator` 0.2.25, `@dietrichgebert/ponytail` 4.10.0, and
  `@upstash/context7-mcp` 4.1.1. Context7 is configured as a remote MCP, so no
  local npm package update was required.

Additional sync 2026-10-24:

- OpenCode V2 plugin migration: `notification.js` now has a V2 default export,
  subscribes to events with cleanup, and runs notification commands without the
  removed V1 `$` helper. Ponytail 5.3.2 and opencode-skill-creator 0.3.6 load
  from the global `plugins` array. The creator's upstream checkout was fast-
  forwarded and moved to `~/Projects/opencode-skill-creator` so its nested
  bundled skills are not discovered multiple times; its installed workflow
  skill is now managed by the plugin.

Additional upstream audit 2026-10-24:

- Reviewed all 65 local skills. Synchronized `expo/skills` at `d5caf7f`,
  including the returned `expo-migrate-module` (now under `expo-experiments`),
  EAS simulator/Observe changes and the current Expo feedback command. Kept
  `expo-tailwind-setup` and `expo-skill-feedback` as legacy local copies;
  the latter retains opt-in telemetry and now submits feedback through the
  current Expo agent CLI. Preserved the local OSS/paid description prefixes.
- Synchronized the installed Matt Pocock engineering and grilling skills at
  `5beb35b`, including the `GLOSSARY.md` terminology and template rename.
  Retained `resolving-merge-conflicts`, which upstream removed, as a local
  legacy copy.
- Synchronized the OpenCode-adapted `impeccable` fork with `pbakaus/impeccable`
  at `9368675` (4.7.1), keeping local agent adapters, skill-base-dir paths and
  structured-question wording. Reviewed its native-relevant changes into
  `impeccable-rn` manually; see that fork's `FORK.md`.
- Synchronized `humanizer` at `8c307f3`. The locally selected skills from
  `vercel-labs/agent-skills` (`063bee9`), `vercel-labs/skills` (`a80e4c9`),
  `juliusbrussee/skills` (`8470b26`), `cloudflare/security-audit-skill`
  (`c1c8a8c`), and `ceorkm/mobile-app-ui-design` (`4c67a0e`) match their
  upstream content. The local `context7-mcp` workflow still matches the
  configured remote MCP's resolve-then-query flow; npm is at 4.4.4, but no
  local npm package is installed. Original skills have no upstream to import.

Additional Matt Pocock intake 2026-10-24:

- Added all stable, previously unselected Matt Pocock skills at `5beb35b`:
  `grill-me`, `handoff`, `implement-spec`, `pr`, `retro`, `teach`,
  `to-questionnaire`, `wait-what`, and `writing-for-agents`. `retro` requires
  `writing-for-agents`, so both ship together. Excluded the upstream
  `skills/in-progress/` experiments, including Claude-specific workflows.

Additional upstream audit 2026-11-09:

- Installed 67 Pstack skills from `michael-denyer/pstack-claude` at
  `0dcb9cc049764a4a11aaf3aa32ae064832ee8ac9` into `skills/pstack/`.
  Published 65 skills through Codex and OpenCode symlinks; retained the
  existing Matt Pocock `tdd` and `teach` aliases. Copied all three licenses,
  the skills-only notice and source version. No native plugin/hook installed.
- Re-synced installed Expo skills against `expo/skills` at `a9e5bd3fa00b`,
  preserving the local OSS/paid description prefixes. Legacy skills absent
  upstream remain unchanged. Restored current EAS Observe resources.
- Re-synced eight changed Matt Pocock skills at `4ae2317ddb22`; other
  installed Matt Pocock skills already matched that upstream.
- Updated the curated `impeccable` fork from `pbakaus/impeccable` at
  `f866ce13beb3`. Applied clean three-way merges to `SKILL.md` and
  `reference/init.md`, preserved local question/path adapters and agent files,
  and updated the engine launchers and checksum manifest (engine 0.1.20).
- Reviewed `impeccable-rn` against the same upstream (4.8.1) without
  importing browser/launcher/comp-specific changes; see its `FORK.md`.
- Updated `mobile-app-ui-design` against `ceorkm/mobile-app-ui-design`
  at `0ad61f025fc6`. Other checked third-party skills, including
  `vercel-react-native-skills`, `find-skills`, `humanizer`,
  `junior-to-senior`, and `security-audit`, required no content update.
- A pre-sync copy of the 34 touched skill directories is at
  `~/.cache/camskills-backups/2026-11-09-before-upstream-sync/`.

Cam Route integration 2026-11-09:

- Added local `cam-route` and `ai-native-workflow` skills to coordinate
  existing skills by intent and risk. No third-party code is vendored by
  these two skills. They do not enable native Pstack hooks or auto-merges.
- Exposed both to Codex and OpenCode through the normal symlink structure.
- Local Codex/OpenCode `AGENTS.md` pointers activate routing on multi-step
  development tasks; ordinary questions remain outside the engineering loop.

Additional upstream audit 2026-11-22:

- Updated Pstack skills-only from `0dcb9cc` to `d4a3f166b64e61ce0bbbb530238d3f6d13c772f2`
  (v0.9.147). Preserved the 67-skill collection and the existing
  Matt Pocock `tdd`/`teach` public aliases. Removed obsolete upstream
  reference files and added current ones without installing native hooks.
- Updated Expo skills from `a9e5bd3` to
  `88d9bd79f3fa8452a778fbac65bae162c0b32ce4`, preserving the
  `Framework (OSS).` and `EAS service (paid).` local description prefixes.
  Legacy Expo adapters remain local.
- Reconciled the OpenCode/Codex-adapted Impeccable fork from `f866ce1` to
  `b49177d32788f2dc585c42831d845dacf1ebed2c` (v4.10.0),
  including launcher engine 0.1.27, while retaining path and question-tool
  adaptations. Re-reviewed `impeccable-rn` against that revision without
  importing web-only motion capture and browser workflows; see `FORK.md`.
- Updated Humanizer from `0ef9fe5` to
  `a32f24407364c74c812b43c15926d638bee1e072` (v4.0.0).
  Matt Pocock, Vercel Agent Skills, Vercel skills, security-audit, mobile-app-ui-design
  and junior-to-senior were checked; no relevant installed skill content changed.
- Preserved the pre-existing local `doc-system` modification. Pre-sync backups
  live under `~/.cache/camskills-backups/2026-11-22-before-upstream-sync/`.
- Added `skill-updater`, backed by `scripts/skill-updater.py`, the
  `skill-updater-sources.json` manifest and `skill-updater.lock.json` SHAs.
  It checks remote revisions, reconciles only safe changes with backups, blocks
  conflicts and requires explicit fork intake. No commits, pushes or npm plugin
  installations were performed as part of this audit.

Additional upstream audit 2026-12-05:

- Updated Pstack from `d4a3f166b64e61ce0bbbb530238d3f6d13c772f2` to
  `12c312016126ccb7243fb2e8103580ffbb1e0dde` (v0.9.177): 94 updater
  file operations, including watch-pr, transcript indexing, unattended-work
  guidance and principle agent metadata. Added the stable `reframe` skill
  by explicit intake; 68 vendored and 66 discoverable Pstack skills. Kept
  MIT licenses and Matt Pocock `tdd`/`teach` aliases; no native hooks installed.
- Updated Expo from `88d9bd79f3fa8452a778fbac65bae162c0b32ce4` to
  `1223b9b2e3e2081f6728369472601990515d9c58` (49 operations), including
  EAS simulator references and safer preview links. Preserved OSS/paid
  description prefixes and legacy adapters. The new experimental
  `expo-mascot` was not added: it is a separate Rive/art workflow outside
  the existing selected collection.
- Updated Matt Pocock from `abeeaf95660ba9e8b7c753eb38f441ca707a8823` to
  `f72828b1963140a33111a18bb3c4c64ebac305bc` (17 operations), including
  delegation, domain-modeling formats, handoff and workflow guidance.
- Advanced Vercel Skills from `57217cf86ba38148a57af9e90d14a4c049558330` to
  `71e158fd4abf3aa2f1c9d51d06e83d74a1cfa862`; selected files were unchanged.
  Vercel Agent Skills, Humanizer, Junior-to-Senior, Security Audit and
  Mobile App UI Design remain at their pinned revisions.
- Manually reconciled Impeccable `b49177d32788f2dc585c42831d845dacf1ebed2c`
  to `fd00b34ef636a3b69b82e500b18370664dc9274e` (skill 4.13.1, engine
  0.1.35). Preserved Codex/OpenCode adapters; restored five missing playbook
  references and included upstream Apache license/notice. RN fork now
  tracks individual findings (2.1.1-rn-curated) without adding web or CLI
  dependencies; see its FORK.md.
- Applied 160 automatic operations using the existing updater after a
  successful dry run. Backups retained under `~/.local/state/camskills/upstream-backups/`.
  Updated Cam Route for explicit `reframe` use and repaired an outdated
  Codex EAS App Stores copy with the installer's backup-and-link flow.
  Preserved the pre-existing uncommitted doc-system edit separately.

Upstream audit 2026-12-12 (2026-12-13 UTC):

- Pstack: `12c312016126ccb7243fb2e8103580ffbb1e0dde` ->
  `6ebb13ae532cc41940b4b03a1034cb2bcf981fbb` (131 operations). Adds Lean
  support to statechart, improves watch-pr and Codex goal/wake-up guidance,
  and adds Freehand runtime mapping. Kept the skills-only distribution.
- Expo: `1223b9b2e3e2081f6728369472601990515d9c58` ->
  `6ec5639dbb9c75b2e5ee89ff7f0b2c1c0bae9f1f` (11 operations). SDK 59
  migration references for calendar, contacts and media library, beta
  detection, and EAS simulator network-request guidance.
- Matt Pocock: `f72828b1963140a33111a18bb3c4c64ebac305bc` ->
  `8497ce434abe59d36dc159ef47d46b4f84912c4f` (10 operations), including
  TDD mock-drift guidance and workflow updates.
- Vercel Agent Skills: `5a37a6329fbad3666c3207392a6a7c0110e92efb` ->
  `18e8440f8e9eebe072fe1617bf19af957e942a97` (4 operations), including
  the React Native compiled reference rename to REFERENCE.md.
- Vercel Skills: `71e158fd4abf3aa2f1c9d51d06e83d74a1cfa862` ->
  `d6a9216cb6f70efaec9906aa923dd4a3d4b1f5a3` (no selected file changes).
- Humanizer: `a32f24407364c74c812b43c15926d638bee1e072` ->
  `5b35b0f0d205cdfc36fc3f07930ca5ed1751a2e3` (1 operation, v4.1.0),
  preserving en dashes for numeric ranges and established notation.
- Security Audit: `c1c8a8c1471069fb0e188eeaff69b8e8db6564a8` ->
  `b76cf16b6b6b9d386f37ca15dbc8b4d292c9a7f6` (74 operations). Introduces
  scripted unit/diff reviews, threat models, context, dependency and
  delegation workflows; full audits remain opt-in.
- Junior-to-Senior and Mobile App UI Design remain at their pinned revisions.
- Impeccable: manually reconciled from
  `fd00b34ef636a3b69b82e500b18370664dc9274e` (4.13.1) to
  `6a5c946804d4429fbc04662917b5f1d1cd276be9` (4.13.8, engine 0.1.42).
  The review identifies 28 changed upstream files, including removal of
  foundations.md and extensive launcher, live, critique and documentation
  changes. Reapplied the portable skill-root placeholder and structured
  question adapters; retained Codex metadata and updated the upstream
  notice. The RN fork (2.1.2-rn-curated) adopts fixture freshness checks and
  refinement/redesign distinctions without web tooling. Both forks backed
  up under `~/.local/state/camskills/upstream-backups/20261213T054632964741Z-impeccable`.
- Applied 231 automatic operations after a successful dry run. Backup:
  `~/.local/state/camskills/upstream-backups/20261213T054126589445Z`.
  Preserved the existing doc-system edit. No plugins or hooks installed.
  Repository tests passed (18 Python, 5 route checks); doctor reported
  133 linked skills per agent, no broken or conflicting links.

- Ponytail: vendored the seven official skills at
  `5cc61361772831d090f2f4c37129580d3be692ff` (the skills match npm 5.4.0,
  commit `4b36f09c2754e7663f93afe1ee8b79b684e59356`). Each skill includes
  the MIT license. Preserved the upstream review, audit, debt and explicit
  task-to-PR workflows; adapted activation, help and benchmark source for
  skills-only use. Added the Git mirror to the manifest and lock, Codex
  aliases, catalog and Cam Route/AI Native Workflow policies. No automatic
  hooks, persistent mode or native plugin commands are needed. The upstream
  license and skill additions outside the selected seven require review.
  On the local installation, linked all seven skills to both agents and
  disabled only the old OpenCode npm plugin entry (5.3.2), with a config
  backup at `~/.local/state/camskills/upstream-backups/20261213T054821399311Z-ponytail-plugin/`.
  Other plugins, cached packages and user data were preserved. The new
  skills replace automatic injection with explicit/contextual invocation.

## Reverse engineering intake — 2026-12-13

- Android Reverse Engineering: `SimoneAvogadro/android-reverse-engineering-skill` @ `83b71755a54cb5d236242c64cb8efb54ce0a6924` (Apache-2.0). Portable paths and explicit dependency approval; notices retained.
- Rekit: `batteryshark/rekit` @ `a1cd79de6ea9a3ed592993d752bcd940323cbb00` (Apache-2.0). Only `bin-triage` and `hex-view`, using standalone Python scripts rather than CLI/plugin. Both sources tracked in review mode.
- P4nda0s/reverse-skills @ `a2baa31c58a3567977188414da68c8c842057152`: MIT stated in README but no standalone license; deferred pending licensing and portability review.
- zhaoxuya520/reverse-skill @ `b972ad0e90f26d8f044828f004da22a4a585da12`: deferred; coupled tool bootstrap and broader scope.
- AthenDrakomin-hub/agent-skills @ `df736dbcb32100d5eefc84005dd0653978efc2b8`: deferred; overlapping router and broader live-service workflows.
- Pstack already contains `how`, `why`, `arena`, `interrogate`, `figure-it-out`, `swarm`, `technical-writing` and `show-me-your-work`; no duplicate imports.

## Upstream refresh — 2026-12-22 (Managua)

- Online check followed by an offline dry run and sync against the freshly
  fetched revisions: 121 file operations, no reconciliation conflicts.
  Backup: `~/.local/state/camskills/upstream-backups/20261223T035532224409Z`.
- Pstack `3e3a9cb01fa805011d72b286a79ea873c415ed16`: 56 operations;
  watch-PR, statechart, reflection, and shared runtime helpers.
- Expo `759923e0f388dbdab41d014a47fbf87a74bf6621`: 5 operations;
  Matt Pocock `6634aff3416b6cd9cc6ac825ab68349096ff35eb`: 9 operations.
- Vercel skills `248fea646fa7fdc2ebee05b7c083550047bc884b` and
  Humanizer `772ddef05eaca885ea74a24eb3ff56c96a200a3b`: one operation each.
- Security audit `ff8913ca900023b4b50b7d0db54fb9c321d7d29f`: 49 operations,
  including safer file/git access and coverage/validation helpers.
- Ponytail `c01848810e995f356b91dfcf5d1d24fa8c5dda67`: no changes in the
  installed skill paths. Four other sources remain at their pinned revisions.
- Protected forks were reviewed for change lists only, not reconciled:
  Impeccable `e5dff61ece40654c2c8e7eb0b8149eab3c3b25f7` (25 files,
  including engine/launcher and design references) and Android RE
  `b26078b80b953061739e1edecca1fc3a1d7f00dc` (9 files, including dependency
  installation and decompilation scripts). Keep existing pinned locks until
  manual intake of the portable adaptations is complete (including RN).
- Setup now supports Claude Code via canonical skill links. No hooks, plugins,
  credentials, or agent settings are changed. The OpenCode-specific
  `skill-creator` is excluded from Claude's catalog installation.

### Manual fork intake — 2026-12-22 (Managua)

- Impeccable `e5dff61ece40654c2c8e7eb0b8149eab3c3b25f7`: now 4.13.20,
  engine 0.1.55. Reviewed 25 changed files, manually resolved the portable
  skill-root and structured-question conflicts. Kept command quoting and
  browser-MCP fallback changes; the launcher and checksum manifest match
  the new engine. No hooks, plugins or downloaded executables were run.
- Impeccable RN 2.1.3-rn-curated: updated native text casing guidance for
  Turkish/Azerbaijani only. No web runtime, launchers or comps imported.
- Android Reverse Engineering `b26078b80b953061739e1edecca1fc3a1d7f00dc`:
  reviewed nine changed mapped files, integrated timeout/thread/heap flags,
  bundle partial failures, dependency-install and Windows handling fixes.
  Retained portable paths, authorized-artifact and dependency approval rules.
  Omitted new upstream ad-analysis/SDK-neutralizer workflows and their
  dependency commands, because this fork remains static analysis only.
  License/notices retained and the upstream disclaimer link repaired.
- Backup of the pre-intake files:
  `~/.local/state/camskills/upstream-backups/20261223T040008524199Z-manual-forks`.
- Validation: 23 Python tests, 5 router tests, shell/JS syntax, engine
  checksum manifest and local Markdown references; four isolated fake-jadx
  smoke checks (thread/heap, invalid flags, timeout, bundle partial failures).
  `setup doctor` reports 152 Claude links and no conflicts. Live Claude
  2.1.357 slash-command tests confirmed `/cam-route` reads its personal
  route map and `/ponytail ultra` applies the minimal-solution policy.
  Windows execution and real decompilers were not exercised; the Impeccable
  engine binary was not downloaded or invoked. No router changes necessary.
