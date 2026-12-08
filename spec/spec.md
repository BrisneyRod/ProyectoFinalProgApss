# Especificación funcional y no funcional — MarsMatch

**Estado:** requisitos y criterios revisados y acordados por ambos integrantes, según confirmación de Brisney. El equipo continúa sin aprobación del profesor y no se afirma que exista.
**Versión:** 0.1  
**Base:** `docs/propuesta.md`  
**Plataforma objetivo:** Android, aplicación Flutter/Dart, entrega del MVP como APK.

## 1. Propósito

Definir el alcance verificable del MVP de MarsMatch antes de implementar funcionalidades. El MVP ayuda a estudiantes y público general a explorar datos ambientales verificados de seis ubicaciones terrestres propuestas como análogos, mostrando sus fuentes, unidades, períodos y limitaciones.

Esta especificación no afirma que las ubicaciones sean equivalentes a Marte. La comparación y el índice de similitud quedan sujetos a una decisión posterior respaldada por investigación y datos comparables.

## 2. Alcance

### Incluido en el MVP

- Aplicación móvil Flutter para Android.
- Catálogo local de seis ubicaciones: Arenal del Chimborazo, Sierra Negra (Galápagos), Desierto de Atacama, Valle de la Muerte, Cráter Haughton y Valles Secos de McMurdo.
- Consulta de una ficha ambiental por ubicación.
- Presentación de variables verificadas con unidades, período de cobertura y fuente.
- Acceso sin conexión a los datos incluidos o almacenados localmente.
- Presentación comprensible de estados de carga, ausencia de datos y errores recuperables.
- Referencias y explicación de limitaciones de los datos.
- APK instalable generado como artefacto de entrega.

### Condicionado a investigación y aprobación de alcance

La comparación con Marte, puntuaciones, ponderaciones y ranking solo se incorporarán mediante una actualización aprobada de esta especificación que documente: fuentes marcianas citables, correspondencia de variables, escalas espaciales y temporales, normalización, ponderaciones, datos faltantes, límites e interpretación. No se mostrarán porcentajes ni rankings antes de esa aprobación.

### Fuera de alcance

- Backend remoto, autenticación y perfiles de usuario.
- Chatbot dentro de la aplicación.
- Servicios de pago.
- Datos personales reales.
- Afirmaciones de equivalencia o certificación científica.
- Comparación o puntuación basada en valores inventados o sin fuente trazable.

## 3. Usuarios y necesidad

**Usuario principal:** estudiante o persona interesada en Marte y en ambientes extremos terrestres, sin conocimientos especializados necesarios.

**Necesidad:** explorar lugares y entender qué muestran sus datos ambientales, de dónde provienen y qué conclusiones permiten o no permiten obtener.

## 4. Requisitos funcionales

- **RF-01 — Explorar ubicaciones:** la aplicación debe mostrar el catálogo de las seis ubicaciones acordadas, con nombre visible y un resumen suficiente para distinguirlas.
- **RF-02 — Abrir ficha:** al seleccionar una ubicación, la aplicación debe mostrar su ficha ambiental correspondiente.
- **RF-03 — Presentar variables:** la ficha debe mostrar únicamente variables cuyos datos hayan sido validados, con nombre legible, valor o resumen temporal, unidad y período aplicable.
- **RF-04 — Mostrar procedencia:** la ficha debe identificar la fuente de cada conjunto de datos y ofrecer acceso a la referencia disponible.
- **RF-05 — Explicar cobertura y limitaciones:** la aplicación debe presentar período de cobertura verificado y advertir sobre limitaciones pertinentes, incluyendo datos ausentes o diferencias entre una estimación de NASA POWER y una observación local cuando corresponda.
- **RF-06 — Consulta sin conexión:** el usuario debe poder consultar el catálogo y los datos que forman parte del almacenamiento local sin conexión a Internet.
- **RF-07 — Manejar ausencia de información:** si una variable no cuenta con datos válidos para la ficha, la aplicación debe indicarlo claramente y no sustituirla por un valor supuesto.
- **RF-08 — Manejar fallos recuperables:** ante un fallo de lectura local, la aplicación debe mostrar un mensaje comprensible y permitir volver al catálogo o reintentar cuando sea pertinente.
- **RF-09 — Presentar fuentes:** la aplicación debe incluir una vista o sección accesible con fuentes de datos y notas generales de interpretación.
- **RF-10 — APK:** el proyecto debe poder generar un APK de Android para la versión acordada del MVP.

## 5. Requisitos no funcionales

- **RNF-01 — Plataforma:** la aplicación se desarrollará con Flutter y Dart y su entrega objetivo será Android APK.
- **RNF-02 — Persistencia local:** la app usa una base SQLite empaquetada como asset y una copia local de solo lectura para consultar los datos sin conexión; la decisión está descrita en `docs/arquitectura.md`.
- **RNF-03 — Separación de responsabilidades:** interfaz, lógica de presentación, reglas del dominio y acceso a datos tendrán responsabilidades diferenciadas, con MVVM o alternativa justificada en `docs/arquitectura.md`.
- **RNF-04 — Asincronía:** las operaciones asíncronas deberán comunicar estados de carga, éxito y error sin bloquear indebidamente la interfaz.
- **RNF-05 — Trazabilidad científica:** todo dato ambiental visible deberá poder rastrearse hasta una fuente y metadatos de período y unidad.
- **RNF-06 — Integridad:** valores faltantes, inválidos o marcadores de ausencia de la fuente no se tratarán como mediciones válidas.
- **RNF-07 — Seguridad y costo:** el MVP no requerirá servicios de pago, no incorporará secretos y validará cualquier entrada externa que eventualmente se añada.
- **RNF-08 — Comprensibilidad:** etiquetas, unidades, mensajes de error y notas de límites estarán redactados para público no especializado.
- **RNF-09 — Calidad:** el código deberá pasar análisis estático y pruebas automatizadas definidas para cada funcionalidad; CI verificará análisis, pruebas y compilación en pull requests.

## 6. Criterios de aceptación

- **CA-01:** el catálogo contiene exactamente las seis ubicaciones acordadas y ninguna entrada duplicada.
- **CA-02:** desde el catálogo se puede abrir cada ficha y volver al catálogo.
- **CA-03:** cada variable presentada incluye unidad, período verificado y fuente trazable.
- **CA-04:** una variable faltante o inválida se identifica como no disponible y no aparece como cero ni como valor inventado.
- **CA-05:** las fichas y metadatos incluidos se pueden consultar con el dispositivo en modo avión.
- **CA-06:** una limitación relevante de los datos es visible desde la ficha o una sección de fuentes accesible desde ella.
- **CA-07:** los errores de lectura se informan con un mensaje comprensible y no cierran inesperadamente la aplicación.
- **CA-08:** una compilación Android del proyecto produce un APK instalable en un dispositivo o emulador compatible definido en el plan de validación.
- **CA-09:** análisis y pruebas automatizadas se ejecutan en CI para cada pull request y el estado de la revisión queda visible en el repositorio.
- **CA-10:** no se presenta un índice, porcentaje o ranking de similitud hasta aprobar una revisión de alcance con fuentes, método y pruebas documentadas.

## 7. Estado de implementación y decisiones pendientes

- Los seis CSV NASA POWER ya se incorporaron y pasaron los controles estructurales y de plausibilidad acotados que describe `docs/validacion_ubicaciones.md`. La representatividad espacial no queda certificada.
- Las fichas presentan observaciones mensuales originales, unidades, período, fuentes y límites; no calculan agregaciones científicas nuevas.
- El almacenamiento elegido e implementado es SQLite empaquetado, con copia local de solo lectura para la app Android.
- Los modelos y el repositorio compartido ya están implementados y consumidos por la interfaz; `docs/contratos_datos.md` registra el contrato observado en el código y permanece como borrador sujeto a revisión conjunta.
- El servidor MCP local de solo lectura está implementado, integrado en `main` y verificado por CI. Su aceptación académica debe contrastarse con la rúbrica del curso.
- El Agent Skill propio está implementado y su evaluación cualitativa está documentada en docs/evaluacion_skill.md.
- Los criterios de rendimiento, accesibilidad y versión mínima de Android deben concretarse con la rúbrica y el dispositivo de entrega.

## 8. Trazabilidad académica

| Evidencia esperada | Relación con esta especificación |
|---|---|
| `docs/propuesta.md` | Problema, usuarios, MVP, flujo y organización del equipo |
| `spec/spec.md` | Requisitos y criterios de aceptación revisados y acordados por ambos integrantes |
| `spec/escenarios_bdd.md` | Comportamiento esperado expresado en Given/When/Then |
| `docs/arquitectura.md` | Capas, patrón, persistencia y decisiones tecnológicas |
| `test/` e `integration_test/` | Verificación automatizada de reglas y flujo principal |
| `.github/workflows/` | Análisis, pruebas y compilación por pull request |
| `docs/bitacora_ia.md` | Prompts, decisiones humanas, verificaciones y errores reales del agente |

