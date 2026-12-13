---
name: skill-updater
description: >-
  Comprueba y sincroniza las skills externas de CamSkills con sus repositorios
  upstream. Preserva forks curados, overlays Expo, licencias, cambios locales y
  alias de Codex/OpenCode. Usa esta skill cuando pidan actualizar, comparar,
  mantener o auditar las versiones de CamSkills, Pstack, Impeccable u otras
  skills de terceros. No actualiza por defecto plugins npm ni ejecuta hooks.
---

# Skill Updater

Mantén CamSkills actualizado mediante fuentes Git fijadas en un manifiesto y
revisiones reproducibles. Trabaja en el checkout de CamSkills, no sobre las
copias de skills que un agente pueda haber instalado fuera de él.

## Contrato de seguridad

1. Inspecciona primero `git status --short`. No borres ni sobrescribas
   cambios preexistentes de skills propias o de terceros.
2. Usa `scripts/skill-updater.py`; evita `npx skills update` sobre toda la
   colección. El updater no ejecuta scripts externos ni instala plugins.
3. `check` y `review` son solo lectura respecto a CamSkills; pueden
   descargar objetos Git en la caché. `sync --dry-run` también es solo lectura
   del checkout. `sync` crea respaldos **antes** de modificar skills.
4. Un archivo curado con cambios que no se pueden reconciliar detiene el lote.
   Inspecciona el conflicto y el origen; nunca apliques `--force`, descartes
   los cambios locales ni adelantes el lock para encubrirlo.
5. Los forks `impeccable` e `impeccable-rn` requieren intake humano. El
   comando no debe sustituir sus adaptaciones OpenCode/Codex o sus contratos
   nativos con material web.
6. No actualices `cam-route` hasta terminar upstream, forks, updater y
   verificaciones. No hagas commit ni push sin permiso explícito.

## Flujo

Desde `/home/caml/camskills` (o el checkout activo de CamSkills):

```sh
# Consulta remotos y muestra cambios potenciales sin modificar skills.
python3 scripts/skill-updater.py check

# Solo una fuente:
python3 scripts/skill-updater.py check --source pstack

# Aplica cambios reconciliables y guarda respaldos.
python3 scripts/skill-updater.py sync

# Simula la operación de escritura.
python3 scripts/skill-updater.py sync --dry-run

# Revisión del fork de Impeccable; NO edita el fork.
python3 scripts/skill-updater.py review --source impeccable
```

Los resultados se comparan con
`scripts/skill-updater.lock.json`, que registra la última revisión **integrada**,
no simplemente la última revisión disponible. La procedencia, rutas de origen
y política de cada integración están en `scripts/skill-updater-sources.json`.

Para una revisión manual completada, registra el SHA exacto de upstream solo
después de verificar la adaptación y documentar sus decisiones:

```sh
python3 scripts/skill-updater.py reviewed --source impeccable \
  --revision <SHA-de-40-caracteres> --confirm
```

Este comando es una declaración explícita de que ya se hizo el intake; **no**
realiza la reconciliación automáticamente.

## Clasificación de resultados

- **current:** el upstream sigue en el SHA fijado, sin actualización pendiente.
- **update:** se propone o aplica una reconciliación de archivos de una skill
  ya instalada; se conservan prefijos Expo y modificaciones sin conflicto.
- **review:** hay novedades en un fork protegido que requieren evaluación.
- **blocked:** conflicto, destino inseguro, fuente de caché inesperada o
  revisión base no disponible; no se adelanta el lock.

Las skills originales (`cam-route`, `ai-native-workflow`, `doc-system`,
etc.) no se sincronizan desde repositorios ajenos. Para software que se
instala como plugin, por ejemplo OpenCode Skill Creator o el adaptador npm
de Ponytail, evalúa las versiones e instalación por separado. La colección
Ponytail `skills-only` sí forma parte del manifiesto Git: conserva sus
adaptaciones portables y no reinstales el plugin ni sus hooks.

## Verificación y cierre

```sh
python3 -m unittest discover -s tests -v
node --test scripts/check-cam-route.mjs
./setup doctor
git diff --check
git status --short
```

Comprueba `SKILL.md`, rutas relativas internas y licencias de los paquetes
cambiados. Si upstream elimina un recurso, verifica que ninguna referencia
de la versión actual lo necesite antes de declarar el lote listo.

Registra la fecha, SHA y diferencias relevantes en `UPSTREAM.md`. Finalmente
adapta `cam-route` solo si hay nuevas skills, deprecaciones o contratos de
routing distintos. Las skills vinculadas por el instalador usan symlinks:
una actualización del checkout se refleja en el agente sin reinstalar todo.
