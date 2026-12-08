# Estado de la fase inicial compartida — MarsMatch

**Nota de vigencia (2026-12-07):** este archivo conserva el registro de la fase inicial y varios pendientes corresponden a ese corte. El estado actual del cierre está en docs/checklist_rubrica.md y docs/evidencia_integracion.md: PR #4 y #5 fusionados, Release v1.0 publicada; la retrospectiva compartida fue revisada por ambos, la regla de protección de `main` está activa pero aún sin checks CI obligatorios y la presentación/defensa no se ha realizado. No usar las tablas históricas de abajo como estado actual.

**Fase:** idea y alcance (fase 1 del ciclo del curso), con borradores de fases posteriores preparados para facilitar la coordinación.  
**Repositorio oficial:** `https://github.com/BrisneyRod/ProyectoFinalProgApss.git`  
**Plataforma acordada por el integrante 1:** Flutter para Android, entrega objetivo APK.

## Estado actualizado después de la integración — 2026-12-07

- El PR #3 se fusionó en `main` (commit `7c292b4`) e integra interfaz Flutter, catálogo/fichas SQLite, servidor MCP y CI.
- BrisneyRod aprobó el código en el PR #3. El workflow combinado de Flutter CI terminó en éxito: análisis, cinco pruebas Flutter, siete pruebas Python y build del APK.
- El Integrante 2 reportó una comprobación manual en emulador: catálogo y ficha de Arenal cargaron sin Internet después de un arranque en frío, y se generó el APK release. Para la entrega aún debe adjuntarse evidencia reproducible (captura/grabación, emulador y hash del APK).
- El equipo decidió continuar sin aprobación del profesor; no se presenta esa aprobación como obtenida. Los documentos de alcance, especificación, BDD, arquitectura y contratos siguen como borradores hasta que ambos integrantes acuerden su contenido.
- Para la responsabilidad del Integrante 2 quedan la verificación de activación/evaluación independiente del Agent Skill, comprobar en CI las nuevas pruebas y reportes de cobertura, publicar el APK desde un tag final, comprobar la protección de `main` y adjuntar capturas y evidencias de entrega.

## Qué está preparado

| Entregable | Ubicación | Estado |
|---|---|---|
| Problema, usuario y alcance inicial del MVP | `docs/propuesta.md` | Revisado por el integrante 1; acuerdo entre integrantes pendiente. El equipo continuará sin aprobación del profesor. |
| Requisitos y criterios de aceptación | `spec/spec.md` | Borrador; necesita revisión de ambos |
| Escenarios Given/When/Then | `spec/escenarios_bdd.md` | Borrador; necesita revisión de ambos |
| Capas y arquitectura propuesta | `docs/arquitectura.md` | Borrador; necesita acuerdo sobre decisiones técnicas |
| Contrato de datos para integrar UI y datos | `docs/contratos_datos.md` | Borrador; necesita acuerdo de ambos antes de considerarse interfaz estable |
| Responsabilidades y límites de agentes | `docs/division_trabajo_agentes.md` | Propuesta basada en la división informada por el integrante 1; falta revisión del compañero |
| Instrucciones persistentes para agentes | `AGENTS.md` | Preparadas; deben ser incluidas en el repositorio para que apliquen a ambos agentes locales |
| CSV mensuales NASA POWER para seis ubicaciones | `data/raw/nasa_power/` | Descargados de nuevo desde el endpoint indicado por el material del curso; estructura, cobertura, metadatos y controles amplios de plausibilidad documentados en `docs/validacion_ubicaciones.md` |
| Base SQLite de datos climáticos | `data/processed/marsmatch.sqlite` | Generada con script reproducible; 15 552 observaciones mensuales; fuentes validadas dentro del alcance acotado documentado |
| Esqueleto de aplicación Android Flutter | `pubspec.yaml`, `android/`, `lib/main.dart` | Inicializado en el repositorio oficial con destino Android |
| Asset y acceso SQLite desde Dart | `assets/data/`, `lib/features/locations/` | Seed empaquetada, copia local de solo lectura, modelos de dominio y `LocationRepository`/SQLite implementados |
| Explorador y ficha ambiental (Integrante 1) | `lib/features/locations/presentation/` | Implementación funcional inicial: catálogo, detalle, selector mensual, unidades, fuentes, cobertura, límites y estados de carga/error |

## Decisiones ya expresadas

- Nombre de trabajo: MarsMatch — Encuentra Marte en la Tierra.
- Producto: app educativa para explorar datos ambientales de seis lugares terrestres.
- Plataforma: Flutter/Dart en Android; artefacto final esperado: APK.
- Flujo MVP: explorar las ubicaciones, abrir una ficha ambiental y consultar datos verificados, unidades, período, fuente y límites.
- Almacenamiento local y uso sin conexión son requisitos del MVP; SQLite es la opción propuesta en el contexto del integrante 1.
- No se presentarán puntuaciones de similitud, comparación o ranking hasta validar fuentes marcianas, variables comparables y método reproducible.
- No se requieren servicios pagos, backend remoto, cuentas ni chatbot en el alcance inicial.

## Pendientes para cerrar la fase con ambos integrantes

1. El compañero revisa y acuerda el alcance, especificación, BDD, arquitectura, contratos y división de responsabilidades.
2. Acordar si el MVP inicial contiene solo catálogo/fichas o también comparación ambiental descriptiva sin índice; la propuesta actual condiciona similitud y ranking a la validación científica.
3. Continuar el MVP según la rúbrica disponible y los acuerdos reales entre integrantes, registrando que no se obtuvo aprobación del profesor.
4. Mapear cada criterio de la rúbrica disponible a un artefacto verificable y separar los acuerdos del equipo de la evidencia técnica.
5. Acordar cuáles borradores se actualizarán y quién los revisa antes de publicarlos.

## Estado de la responsabilidad del Integrante 2

La interfaz, la integración SQLite, la CI y el flujo principal ya están en `main`. Se añadió localmente el Skill `marsmatch-delivery-review` con una primera evaluación; falta confirmar su descubrimiento en una sesión nueva y obtener revisión independiente. Se añadieron dos pruebas widget nuevas para Match y Favoritos; CI debe confirmar su ejecución. Las fixtures de UI son ficticias y no deben presentarse como mediciones NASA.

## Qué no significa este estado

Los documentos de fase inicial son artefactos de planificación. La nota histórica del 2026-12-01 que sigue en versiones anteriores describía el estado antes de integrar la interfaz, MCP, CI y pruebas; ya no representa el estado actual. Los CSV NASA POWER y la base SQLite conservan el alcance de validación descrito en `docs/validacion_ubicaciones.md`; no deben confundirse con datos meteorológicos de estaciones locales ni con una equivalencia científica con Marte.
