# Checklist de rúbrica y entrega — MarsMatch

**Base:** extractos de la rúbrica compartidos por el Integrante 2 el 2026-12-07 (defensa/evaluación, reglas del repositorio y uso responsable de IA).  
**Nota:** confirmar que los extractos cubren la rúbrica completa. El equipo decidió continuar sin solicitar ni esperar aprobación del profesor; esta ausencia no se presenta como aprobación. Los estados describen evidencia disponible, no una calificación.

Estados: **Listo** = evidencia localizada; **Parcial** = implementación o evidencia incompleta; **Pendiente** = no realizado o no comprobado.

## Criterios de evaluación

| Criterio | Peso | Estado | Evidencia disponible | Para cerrar |
|---|---:|---|---|---|
| Ciclo de vida y proceso: especificación antes del código, ramas, PRs y bitácora de IA | 20 | Parcial | Borradores de propuesta, especificación, BDD, arquitectura y contratos; PR #3 revisado y fusionado; `docs/bitacora_ia.md` registra herramientas, errores y verificaciones. | Revisar y acordar los documentos entre integrantes; dejar constancia de que se trabajó sin aprobación docente. Explicar el proceso de ramas, revisión e integración en la defensa. |
| Producto funcional y arquitectura: capas, patrón y persistencia | 20 | Parcial | Flutter consulta seis lugares y fichas desde SQLite local; `LocationRepository`, repositorio SQLite y `AppDependencies`; el Integrante 2 reportó navegación sin Internet desde arranque en frío y APK release. | Adjuntar evidencia reproducible del emulador y APK. Acordar el alcance de Match y Favoritos: Match muestra nombres, no variables; Favoritos se conserva solo durante la sesión. |
| Calidad y automatización: pruebas, linter, CI/CD y `main` protegida | 15 | Parcial | CI del PR #3 exitosa; cinco pruebas Flutter y siete Python reportadas; análisis y build APK completados. | Verificar y guardar evidencia de protección de `main` (merge solo por PR y checks obligatorios). Adjuntar prueba final del APK. |
| Agentes e interoperabilidad: MCP y bloque avanzado | 15 | Parcial | MCP local de solo lectura con tres herramientas, pruebas y CI; Skill de Codex y dos casos de evaluación manual en `docs/evaluacion_skill.md`. | Confirmar activación automática en una sesión nueva, pedir revisión independiente a Brisney y volver a evaluar después de publicar artifacts/release. |
| Seguridad: secretos, entradas, dependencias y modelo de amenazas | 10 | Parcial | `docs/seguridad.md`, `.env.example`, lockfiles y workflow OSV para Dart/Python; MCP usa SQLite de solo lectura y parámetros enlazados. | Obtener run OSV verde; verificar historial/settings de secretos y protección de `main`; revisar alertas, actualizar lo que aplique y conservar evidencia. |
| Investigación: algo nuevo, aplicado y verificado | 10 | Parcial | Investigación de datos NASA POWER y MCP; comprobaciones documentadas y herramientas MCP aplicadas a la base real. | Revisar el informe con el equipo, contrastar el requisito con la rúbrica y presentar qué se aprendió frente a coding asistido por agentes. No presentar similitud con Marte sin fuentes/método aprobados. |
| Documentación y defensa | 10 | Parcial | README, arquitectura, validación de datos, MCP, bitácora y registros de integración. | Actualizar y aprobar documentos; preparar demo en vivo y video plan B; practicar preguntas individuales y explicación/modificación del código. |

**Total:** 100 puntos propuestos por la rúbrica. La nota final depende de la evaluación y del aporte individual; este checklist no estima una nota.

## Reglas del repositorio

| Regla | Estado | Evidencia o acción pendiente |
|---|---|---|
| Repo público o acceso de lectura para el profesor | Listo | El repositorio es público; conservar su enlace para la entrega. |
| `main` protegida; solo PR con CI verde | Pendiente de comprobar | Revisar Settings → Branches/Rulesets y guardar captura. La existencia de CI verde no demuestra que `main` esté protegida. |
| Ramas pequeñas, commits claros y revisión de PRs | Parcial | PR #3 tuvo aprobación de BrisneyRod y se fusionó. Mantener esta práctica en próximos cambios y poder explicarla. |
| Sin claves/tokens ni `.env` en el historial; entregar `.env.example` | Parcial | `.env.example` y la regla de uso están documentados; falta escanear el historial y confirmar secret scanning en GitHub. |
| Dependencias verificadas y sin vulnerabilidades conocidas | Parcial | Hay lockfiles y workflow OSV. Falta un run verde de ese escaneo y revisar/registrar cualquier alerta. |
| Release final con tag `v1.0` y APK publicado | Parcial | La CI ahora configura artifact de APK y job de release con checksum para tags `v*`; aún no se ha ejecutado ese workflow ni existe `v1.0`/release publicado. |
| Licencia y créditos de código/recursos de terceros | Pendiente | No se encontró un archivo `LICENSE` en el checkout revisado; elegir licencia y añadir atribuciones de recursos y dependencias según corresponda. |

## Uso responsable de IA

| Criterio | Estado | Evidencia o acción pendiente |
|---|---|---|
| Registrar herramientas, tareas y verificación manual | Parcial | `docs/bitacora_ia.md` tiene entradas MCP, datos e integración. Revisar que cubra las herramientas usadas durante todo el proyecto y completar fuentes/evidencia faltante. |
| Registrar al menos tres errores/propuestas inseguras del agente y cómo se detectaron | Listo, sujeto a revisión | La bitácora registra cuatro errores de desarrollo del agente y su corrección; llevar ejemplos concretos a la defensa. |
| Poder explicar y modificar el código en vivo | Pendiente de demostración | Preparar preguntas individuales y una modificación pequeña que cada integrante pueda explicar. |
| No usar datos personales reales ni enviar datos sensibles a servicios externos | Listo por diseño actual, mantener | La app no requiere cuentas ni recopila datos personales; seguir sin incluir credenciales o información sensible en prompts, fixtures o commits. |

## Aprobaciones y expediente

- BrisneyRod dejó revisiones `APPROVED` del código integrado en el [PR #3](https://github.com/BrisneyRod/ProyectoFinalProgApss/pull/3). Son eventos del mismo integrante y aprueban la integración de código, no la rúbrica ni el alcance académico.
- El equipo indicó que continuará sin aprobación del profesor. No se afirma que exista una aprobación; esta ausencia no bloquea el trabajo técnico.
- El registro de CI, merge y prueba manual reportada está en [`docs/evidencia_integracion.md`](evidencia_integracion.md). Aún faltan captura/grabación del modo sin conexión, datos/versiones del emulador y SHA-256 del APK.
- Los pesos y estados aquí transcriben las capturas compartidas. Si la rúbrica completa contiene más criterios o condiciones, actualizar este checklist antes de usarlo como expediente final.
