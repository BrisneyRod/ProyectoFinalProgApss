# Evidencia de integración y verificación — MarsMatch

**Actualizado:** 2026-12-07  
**Commit integrado en `main`:** `7c292b45a9bba6c36db5e7641af0b2acd08fbf1b`  
**PR de integración:** [#3 — interfaz Flutter, SQLite y MCP](https://github.com/BrisneyRod/ProyectoFinalProgApss/pull/3)

## Evidencia registrada

| Criterio | Resultado y alcance | Evidencia |
|---|---|---|
| Revisión entre integrantes del código integrado | BrisneyRod registró revisiones `APPROVED` en el PR #3 antes de fusionarlo. Las dos revisiones son del mismo integrante; no se cuentan como dos aprobadores distintos. | [Revisiones del PR #3](https://github.com/BrisneyRod/ProyectoFinalProgApss/pull/3) |
| Integración a `main` | PR #3 fusionado el 2026-12-07. Integra UI, SQLite, MCP y el workflow. | [Commit de merge](https://github.com/BrisneyRod/ProyectoFinalProgApss/commit/7c292b45a9bba6c36db5e7641af0b2acd08fbf1b) |
| CI del PR combinado | Workflow `Flutter CI` completado con conclusión `success`. El Integrante 2 reportó cinco pruebas Flutter y siete pruebas Python; también se completaron análisis y build de APK. | [Ejecución 47937652167](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47937652167) |
| Flujo sin Internet | El Integrante 2 reportó que, después de un arranque en frío sin Internet, cargaron el catálogo y la ficha de Arenal en el emulador. | Reporte del Integrante 2, 2026-12-07; falta adjuntar captura o grabación y especificar la versión/configuración del emulador. |
| APK release | El Integrante 2 reportó que generó el APK release. | Falta conservar el archivo entregable y registrar su SHA-256, versión y ubicación de publicación. |

## Aprobación académica y rúbrica

- **Aprobación del profesor:** no se obtuvo. El equipo decidió continuar sin ella y no presenta las revisiones de BrisneyRod como aprobación académica. Esta ausencia queda registrada, pero no bloquea el trabajo técnico.
- **Checklist de la rúbrica:** los criterios y pesos de las capturas recibidas están transcritos en [`docs/checklist_rubrica.md`](checklist_rubrica.md). Confirmar que las capturas cubren el documento completo y actualizar el mapeo si hay más criterios.
- **Alcance y especificación:** `docs/alcance_mvp_propuesto.md`, `spec/spec.md`, `spec/escenarios_bdd.md`, `docs/arquitectura.md` y `docs/contratos_datos.md` siguen siendo borradores hasta que ambos integrantes acuerden su contenido.

## Pendiente para completar el expediente

1. Confirmar que las capturas proporcionadas corresponden a toda la rúbrica y completar cualquier criterio que falte en el checklist.
2. Registrar los acuerdos reales del equipo sobre alcance y especificación.
3. Adjuntar evidencia reproducible de la prueba sin conexión y el APK release con su SHA-256.
