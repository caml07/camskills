# Fork curado de Impeccable para React Native

## Identidad

- Upstream: `pbakaus/impeccable`
- Tipo: fork curado, no espejo funcional
- Base upstream revisada: `c0f495212236129c2e92aaf7714a3a9914569d13`
- Último upstream revisado: `6a5c946804d4429fbc04662917b5f1d1cd276be9` (4.13.8)
- Fecha de revisión: 2026-12-12
- Licencia declarada por el fork: Apache-2.0; conservar notices del upstream si se redistribuyen archivos derivados.
- Resultado de revisión: importados criterios nativos de Operate/Read,
  crítica sin detector web, inspección de estados interactivos, restauración
  del tema/font scale Android y preservación de escritura árabe/persa cuando
  el producto la soporte. Permanecen fuera el launcher, comps y los gates web.
- Revisión 2026-11-09: el delta 4.7.1 → 4.8.1 se concentra en el launcher,
  checksums, live browser, hooks y flujo de decisiones/documentación de comps.
  No se importan cambios: no modifican los contratos nativos de este fork.
- Revisión 2026-11-22: el delta 4.8.1 → 4.10.0 agrega captura y revisión
  de motion web, nuevas referencias de dirección y rúbricas, y guardado de
  auditorías con el launcher. El guardado requiere un launcher que este fork
  deliberadamente excluye; las reglas nativas de accesibilidad, gestos y
  reduced motion ya están contempladas. No se importa código web ni se
  introduce dependencia de launcher en RN.

- Revisión 2026-12-05: el delta 4.10.0 → 4.13.1 añade IDs individuales y
  seguimiento de hallazgos a la crítica. Se adapta este criterio al reporte
  RN sin puntuaciones obligatorias, persistencia CLI ni detector web. El
  cambio en audit.native.md solo cambia la serialización de metadatos del
  launcher; las nuevas reglas de foundations, live, comps y browser se
  mantienen excluidas.

- Revisión 2026-12-12: 4.13.1 a 4.13.8. Se incorporan evidencia visual
  versionada con comprobación de vigencia y la distinción entre refinamiento
  y rediseño explícito. No se importan el launcher, hooks de Codex, comp-led
  builds, browser, puntuaciones obligatorias ni persistencia CLI de informes.

## Qué se importa

- Principios de craft y crítica cuando son independientes de browser.
- Reglas de interacción, accesibilidad, listas, rendimiento y adaptación que tienen contrato nativo.
- Correcciones upstream que no introduzcan DOM, CSS, CSP, browser automation o live HTML.

## Qué se excluye

- `live`, `live-setup`, HMR, CSP, HTML/CSS, browser, detector y hooks web.
- Generación de comps, tableros de decisión y pipelines de imágenes.
- Referencias a hover, focus rings web, DOM portals, ARIA-only y formularios web.

## Mantenimiento

1. Revisar el upstream y su licencia antes de importar cambios.
2. Comparar el diff contra esta lista de exclusiones.
3. Importar manualmente solo cambios RN/nativos.
4. Actualizar este archivo con nuevo SHA y fecha.
5. Validar que la skill solo contenga `SKILL.md`, `FORK.md`, `NOTICE.md` y `reference/*.md` permitidos.

El historial Git conserva el material eliminado; no se archiva dentro de la
skill activa para no volver a cargarlo accidentalmente.
