# Retrospectiva — MarsMatch

**Estado:** ambos integrantes revisaron esta versión integrada. La sección de dgakj conserva el texto que él envió; el estado histórico de PR #4 y la publicación posterior de la Release están diferenciados.

## Hechos del proyecto

- El equipo delimitó la app a seis lugares terrestres, fichas ambientales y datos locales consultables sin conexión. La investigación no produjo una base suficiente para comparar los sitios con Marte mediante un puntaje; Match quedó como selector visual y no afirma equivalencia científica.
- La base NASA POWER se procesa y empaqueta en SQLite. Separar el contrato de repositorio, la implementación SQLite y las pantallas permitió integrar datos e interfaz sin introducir un backend remoto.
- El equipo añadió un MCP local de solo lectura y pruebas para sus consultas. La verificación de SQL parametrizado, `mode=ro` y `query_only` mostró que las etiquetas “read-only” deben respaldarse con controles en el código.
- Los checks de CI, el artifact de Actions y la Release son evidencias distintas. La versión final se publicó como `v1.0`, su checksum se comparó y la APK se verificó en un emulador offline.
- La revisión final encontró documentos que seguían describiendo la Release como pendiente. Mantener la documentación actualizada forma parte del cierre y no se infiere automáticamente de un check verde.

## Aportes individuales

Cada integrante aporta una reflexión propia, basada en hechos que pueda defender en la presentación.

### Integrante 1 — BrisneyRod

En mi parte trabajé con los datos de NASA POWER de los seis lugares, su validación y almacenamiento en SQLite, además del servidor MCP de consulta. Una decisión importante fue no presentar un porcentaje de similitud con Marte: la investigación no encontró una base suficiente para comparar esas variables de manera responsable. Prefiero mostrar las fuentes, períodos y límites de los datos antes que dar una puntuación que parezca científica sin estar justificada.

Durante el desarrollo también vimos que las pruebas ayudan a encontrar supuestos equivocados del agente. Por ejemplo, una prueba esperaba que el catálogo estuviera ordenado por ID cuando el contrato lo ordenaba por nombre; el fallo dejó claro que había que revisar el contrato y la consulta, no cambiar el comportamiento solo para satisfacer una expectativa incorrecta. Las pruebas del constructor también nos ayudaron a conservar los faltantes como `NULL` y a detener entradas que no pasaban validaciones.

Si empezara de nuevo, acordaría y revisaría antes los documentos compartidos, y actualizaría el checklist y el README cada vez que cambiara el estado real de CI o de la Release. Al cierre encontramos documentación que todavía marcaba la Release como pendiente aunque ya estaba publicada. También separaría explícitamente las verificaciones de datos, de integración y de instalación del APK para que cada resultado tenga su propia evidencia.

**Revisión personal:** BrisneyRod confirmó las ideas de esta reflexión. Ambos integrantes revisaron la versión integrada.

### Integrante 2 — dgakj

#### Qué hice y qué verifiqué

Con apoyo de Codex trabajé en la experiencia de MarsMatch en Flutter: el estilo visual, Inicio, la navegación al catálogo y las fichas conectadas a SQLite, además de Match y Favoritos. Match permite seleccionar dos lugares y ver sus nombres; no compara variables ni calcula similitud. Los Favoritos se conservan durante la sesión.

Coordiné sumar la interfaz sobre la rama que ya contenía los datos y el MCP para conservar SQLite. En el PR #3, CI pasó el análisis Flutter, cinco pruebas Flutter, siete pruebas Python y la compilación del APK. También probé el catálogo y la ficha de Arenal en el emulador sin Internet.

Para los entregables finales preparé el Agent Skill, documentación de seguridad, cobertura Python, escaneo OSV y la publicación del APK desde CI; añadí pruebas widget para Match y Favoritos. En las ejecuciones que revisé del PR #4, Flutter CI y OSV pasaron. El APK de Actions se generó, se instaló y se comprobó sin red; su SHA-256 y las capturas están registrados en docs/evidencia_integracion.md. La publicación final con el tag acordado todavía estaba pendiente en ese momento; posteriormente el equipo publicó la Release v1.0, como consta en la actualización de cierre de docs/evidencia_integracion.md.

#### Dificultades y errores

- Al principio me costó distinguir la rama base y la rama a comparar al abrir un PR. Aprendí a dejar main como base y usar mi rama como comparación.
- Git rechazó inicialmente el repositorio por la diferencia de propietario de Windows (dubious ownership); tuve que marcar el repositorio local como confiable.
- La interfaz y los datos podían modificar los mismos archivos de arranque. Integramos desde la rama que ya contenía SQLite y el MCP y verificamos el resultado combinado con CI.
- El nombre Match podía sugerir una comparación ambiental completa. Al revisar el código y la especificación confirmé que solo hay selectores y nombres, así que no añadimos puntuaciones ni ranking sin método aprobado.

#### Qué cambiaría si empezara de nuevo

Desde el principio acordaría con mi compañero los criterios de aceptación, el contrato entre pantallas y datos, y quién integra los archivos compartidos. Configuraría CI y pruebas pequeñas del flujo principal desde el primer prototipo. También guardaría capturas, datos del emulador y el checksum del APK al realizar las verificaciones manuales, para tener la evidencia lista durante el desarrollo.

#### Evidencia

- [PR #3](https://github.com/BrisneyRod/ProyectoFinalProgApss/pull/3)
- [Flutter CI del PR #4](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47961069696)
- [OSV del PR #4](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47961069979)
- [Verificación del merge y APK](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47964814436)
- [Publicación posterior de la Release v1.0](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47967746875)

**Nota de vigencia:** el texto sobre que la Release estaba pendiente describe el estado al revisar el PR #4, no el cierre actual del proyecto. Los resultados de CI citados arriba corresponden a las ejecuciones indicadas; no se extrapolan a ejecuciones posteriores.

## Cierre

Ambos integrantes revisaron la retrospectiva integrada. Al cierre, la regla de `main` exige PR y aprobación, aunque los checks de CI no se pudieron seleccionar como requisitos en GitHub. La ausencia de aprobación docente y los límites actuales de Match deben describirse con honestidad.
