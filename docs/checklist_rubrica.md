# Checklist de rúbrica y entrega — MarsMatch

**Base:** documento completo Proyecto Final, versión 2026-10 (7 páginas), contrastado el 2026-12-07 con `main` en `d1bb1a6124e254da6373e77fc892c930a6038825` y la Release `v1.0`.

Estados: **Listo** = existe evidencia verificable; **Parcial** = hay implementación pero falta aprobación, evidencia o sincronización documental; **Pendiente** = requisito aún no realizado. Este checklist no predice la nota.

## Criterios de evaluación

| Criterio | Peso | Estado | Evidencia y pendiente concreto |
|---|---:|---|---|
| Ciclo de vida y proceso: especificación previa, ramas, PRs y bitácora IA | 20 | Parcial | Hay propuesta, SDD/BDD revisados por ambos, AGENTS.md, PRs y cuatro errores de agente documentados. Queda sincronizar el contrato de datos con la implementación. |
| Producto funcional y arquitectura: capas, patrón y persistencia | 20 | Listo técnicamente / documentación parcial | Flutter consulta seis sitios y fichas desde SQLite local. La APK `v1.0` cargó Inicio, catálogo y ficha de Arenal sin red en Android 14/API 34. Match selecciona dos nombres, sin comparación ni puntaje; Favoritos viven durante la sesión. `docs/arquitectura.md` describe la implementación real. |
| Calidad y automatización: pruebas, linter, CI/CD y protección de `main` | 15 | Parcial | Flutter CI ejecuta análisis, pruebas Flutter/Python, cobertura y APK; OSV revisa lockfiles. Los checks del PR #5 y el workflow de `v1.0` pasaron. La regla de `main` exige PR y aprobación; GitHub no mostró los checks para hacerlos obligatorios en la regla. |
| Agentes e interoperabilidad: MCP y bloque avanzado | 15 | Parcial | El MCP local de solo lectura tiene tres herramientas, pruebas y documentación. El Skill propio se activó en una sesión nueva y detectó los límites de Match y APK; la evaluación es de Codex y no independiente. La activación y los límites están documentados; su mejora está descrita como evidencia cualitativa, no como experimento. |
| Seguridad: secretos, entradas, dependencias y modelo de amenazas | 10 | Parcial | `docs/seguridad.md`, `.env.example`, validación del constructor, consultas SQLite parametrizadas y OSV están. No se verificó de forma reproducible el historial completo de secretos ni los ajustes de secret scanning de GitHub. |
| Investigación: algo nuevo, aplicado y verificado | 10 | Parcial / criterio académico por confirmar | `docs/investigacion.md` cita fuentes y documenta compatibilidad y límites de datos Tierra–Marte; el resultado aplicado fue excluir un ranking no sustentado. No se descargó una serie marciana ni se implementó comparación. No asegurar que esto garantiza los puntos: explicar la evidencia y sus límites en la defensa. |
| Documentación y defensa | 10 | Parcial | README, MIT, créditos, MCP y Release existen. La retrospectiva integra los aportes de ambos y ambos reportaron haberla revisado. La presentación final y el guion están en `presfin/`; queda exponerla y hacer el demo en vivo. |

## Reglas del repositorio

| Regla | Estado | Evidencia / acción |
|---|---|---|
| Repo público o acceso al profesor | Listo | Repositorio público: `BrisneyRod/ProyectoFinalProgApss`. |
| `main` protegida; unión por PR con CI verde | Parcial | Regla activa para `main`: PR obligatorio, una aprobación, se descartan aprobaciones antiguas y se exige aprobar el último cambio; aplica a administradores y no permite force push ni borrado. Los checks Flutter CI y OSV pasaron en `main` (#11 y #7), pero GitHub no los ofreció en la lista de checks requeridos. Añadirlos cuando aparezcan en Settings → Branches. |
| Commits y PRs de ambos; revisión cruzada | Listo según evidencia revisada | Ambos revisaron y aprobaron PRs del otro durante la integración; los estados de revisión constan en GitHub. |
| Sin secretos y entrega de `.env.example` | Parcial | `.env.example` existe y no contiene credenciales; el escaneo completo del historial y el estado de secret scanning no están registrados en el expediente. |
| Dependencias revisadas | Listo para el alcance del escaneo | Lockfiles de Dart/Python y workflow OSV. Checks OSV de PR #5 y del merge pasaron; esto no equivale a una auditoría integral. |
| Release `v1.0` con APK | Listo | [GitHub Release v1.0](https://github.com/BrisneyRod/ProyectoFinalProgApss/releases/tag/v1.0), APK y `SHA256SUMS.txt`; hash comparado y prueba offline documentada en la carpeta de entrega. |
| Licencia y créditos | Listo | `LICENSE` MIT y `CREDITS.md` en `main`. |

## Uso responsable de IA y bloque avanzado

- `docs/bitacora_ia.md` identifica herramientas, verificaciones y cuatro errores observados; se añadió el cierre posterior a la Release sin borrar los estados históricos.
- `docs/evaluacion_skill.md` y `evidencias/skill-activacion-sesion-nueva.md` documentan activación automática en sesión nueva, más la detección de límites de Match/APK. La evidencia de mejora es cualitativa y autoevaluada por Codex; no se presenta como evaluación independiente.
- Ninguna parte de la documentación afirma aprobación del profesor. El equipo decidió continuar sin esa aprobación.

## Cierre pendiente

1. Completo según confirmación de Brisney: ambas reflexiones están integradas y los dos revisaron el documento.
2. Añadir Flutter CI y OSV como checks obligatorios a la regla existente de `main` cuando GitHub los muestre en la lista de status checks.
3. Revisar conjuntamente el contrato de datos v0.2 si se harán cambios posteriores; ya describe los tipos y consultas implementados.
4. Hacer la defensa con demo en vivo sobre alcance, investigación, Skill, MCP y limitaciones, usando los materiales de `presfin/`.
