# Instrucciones para agentes — MarsMatch

## Contexto y fuente de verdad

Este es el repositorio oficial único del proyecto MarsMatch: `https://github.com/BrisneyRod/ProyectoFinalProgApss.git`. Antes de editar, confirma que el directorio actual es este repositorio y revisa `docs/division_trabajo_agentes.md`, `docs/propuesta.md`, `spec/spec.md` y el contrato que afecte al cambio.

El usuario de este espacio es el **integrante 1**. La identidad de quien usa otro agente debe confirmarse explícitamente; no se deduce de la cuenta, rama o editor. Distingue siempre:

- **Integrante 1:** datos NASA POWER y marcianos, validación y procesamiento científico, SQLite climática, modelos/repositorios, explorador y detalle ambiental, algoritmo de similitud tras aprobación, MCP y pruebas de datos/cálculos.
- **Integrante 2:** experiencia visual y tema, pantalla de inicio, ranking/comparador/gráficos solo tras aprobación científica, favoritos, Agent Skill, CI/CD, pruebas de UI y flujo principal.
- **Compartido:** MVP y cambios de alcance, SDD/BDD, arquitectura y contratos entre módulos, seguridad, bitácora IA, revisión cruzada, integración, retrospectiva y defensa. El integrante 1 puede redactar o realizar trabajo compartido; esto no reasigna automáticamente las tareas exclusivas del integrante 2.

## Reglas de trabajo

- No implementar funciones antes de que sus requisitos y criterios de aceptación estén acordados.
- No cambiar contratos compartidos unilateralmente. Proponer el cambio en el documento y coordinarlo con el otro responsable antes de modificar productores y consumidores.
- El integrante 1 es responsable de significado, calidad y procedencia de las mediciones; el integrante 2 es responsable de cómo se presentan e interactúan visualmente.
- Los fixtures deben estar claramente identificados como ficticios/de prueba y nunca mostrarse como datos científicos reales.
- No inventar fuentes, métricas, pesos, resultados, errores del agente, pruebas, aprobaciones, commits ni revisiones.
- No incluir datos marcianos o índice/ranking hasta documentar fuentes oficiales, variables comparables, método, normalización, pesos, faltantes y limitaciones, y actualizar la especificación.
- Mantener los cambios pequeños y revisar archivos existentes antes de reemplazarlos.
- No hacer commits, pushes ni merges sin autorización explícita del usuario de la sesión.
- Si falta una decisión, explicar el impacto, dejarla pendiente y avanzar solo en trabajo independiente autorizado.

## Estado del proyecto

La app integrada y la licencia MIT están en main; la Release v1.0 con APK y checksum está publicada. La prueba offline de la Release y sus límites están en docs/evidencia_integracion.md. Match no calcula similitud ni ranking y Favoritos son temporales. La regla de protección de main exige pull request y aprobación del último cambio; GitHub aún no permitió añadir los checks de CI a la regla. La retrospectiva compartida fue revisada por ambos integrantes. La presentación final y el guion están incluidos en `presfin/`; falta su revisión final y realizar la defensa.
