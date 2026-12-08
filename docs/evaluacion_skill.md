# Evaluación del Agent Skill — MarsMatch

**Skill:** [marsmatch-delivery-review](../.agents/skills/marsmatch-delivery-review/SKILL.md)
**Actualización:** 2026-12-07
**Naturaleza:** evidencia de evaluación de Codex; no equivale a aprobación del curso ni evaluación independiente de un compañero.

## Activación en una sesión nueva

En la sesión nueva de Codex CLI documentada en [`evidencias/skill-activacion-sesion-nueva.md`](../evidencias/skill-activacion-sesion-nueva.md), el prompt no nombró el Skill. Codex lo seleccionó, leyó sus instrucciones e identificó correctamente que Match no compara variables y que build, artifact y Release son estados distintos. Por tanto, **la activación automática quedó observada** en esa sesión. Esa prueba ocurrió antes de la publicación de `v1.0`; no se afirma que esa misma sesión verificara el release final.

## Caso 1 — ¿Match compara los lugares?

- **Riesgo antes de revisar el código:** inferir por el nombre de la pestaña que existe una comparación científica.
- **Hallazgo al revisar:** la UI deja elegir dos lugares y mostrar sus nombres; no consulta ni compara series y no calcula similitud o ranking. CA-10 de `spec/spec.md` condiciona dichos resultados a fuentes y método aprobados.
- **Resultado del proceso:** se aclaró el README y se añadió una prueba widget para la selección. La evaluación inicial registró cinco comprobaciones cubiertas por el Skill; ese conteo es autoevaluado, no una medida independiente.
- **Estado final:** selector implementado; cálculo comparativo fuera del alcance actual.

## Caso 2 — ¿El APK está listo para entregar?

La evaluación inicial separó tres cosas que suelen confundirse: compilar un APK, subir un artifact de Actions y publicar una GitHub Release. En ese momento `v1.0` aún no existía, por lo que el veredicto parcial era correcto para el estado revisado.

Después se fusionó el PR #5, se publicó `v1.0`, se descargó el APK, su SHA-256 coincidió con `SHA256SUMS.txt` y la app se probó sin Internet en Android 14/API 34. Esa verificación posterior está registrada en [`docs/evidencia_integracion.md`](evidencia_integracion.md) y en el expediente local de entrega. Es una comprobación del APK final; no se atribuye a la sesión original del Skill.

## Mejora observada y límite

El procedimiento llevó a reemplazar una conclusión superficial (“Match ya compara”) por una afirmación acorde al comportamiento, identificar una prueba widget faltante y aclarar el README. Esto es evidencia cualitativa de utilidad del Skill, no un experimento controlado ni una puntuación independiente. La evidencia de activación y los cambios relacionados están en el PR #4 y la sesión nueva registrada arriba.

## Alcance académico

El proyecto eligió el Agent Skill como bloque avanzado. Se aporta un Skill de proyecto, un caso de activación automática sin invocarlo por nombre y casos que detectan límites de Match y del APK. No se afirma que el profesor haya aprobado el bloque avanzado. La defensa debe explicar qué resultado produjo el Skill, qué se verificó a mano y qué límites tiene la evaluación.
