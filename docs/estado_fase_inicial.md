# Estado de la fase inicial compartida — MarsMatch

**Fase:** idea y alcance (fase 1 del ciclo del curso), con borradores de fases posteriores preparados para facilitar la coordinación.  
**Repositorio oficial:** `https://github.com/BrisneyRod/ProyectoFinalProgApss.git`  
**Plataforma acordada por el integrante 1:** Flutter para Android, entrega objetivo APK.

## Qué está preparado

| Entregable | Ubicación | Estado |
|---|---|---|
| Problema, usuario y alcance inicial del MVP | `docs/propuesta.md` | Revisado y aprobado por el integrante 1; aprobación del compañero/profesor no registrada |
| Requisitos y criterios de aceptación | `spec/spec.md` | Borrador; necesita revisión de ambos |
| Escenarios Given/When/Then | `spec/escenarios_bdd.md` | Borrador; necesita revisión de ambos |
| Capas y arquitectura propuesta | `docs/arquitectura.md` | Borrador; necesita acuerdo sobre decisiones técnicas |
| Contrato de datos para integrar UI y datos | `docs/contratos_datos.md` | Borrador; necesita acuerdo de ambos antes de considerarse interfaz estable |
| Responsabilidades y límites de agentes | `docs/division_trabajo_agentes.md` | Propuesta basada en la división informada por el integrante 1; falta revisión del compañero |
| Instrucciones persistentes para agentes | `AGENTS.md` | Preparadas; deben ser incluidas en el repositorio para que apliquen a ambos agentes locales |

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
3. Confirmar decisión de persistencia/entrega local (SQLite empaquetado o seed) antes de implementar.
4. Confirmar con el profesor que tema y alcance del MVP están aprobados y registrar evidencia o comentarios reales. No asumir que ya hubo aprobación.
5. Una vez acordados los documentos, publicarlos en el repositorio oficial mediante la estrategia de GitHub que definan los integrantes. No hacer commits, pushes ni merges sin autorización.

## Qué puede empezar el integrante 2 mientras tanto

Puede iniciar bocetos visuales, componentes y navegación de explorador/detalle usando los seis IDs de `docs/contratos_datos.md` y fixtures explícitamente ficticios. No debe afirmar que fixtures son datos de NASA ni inventar resultados de Marte. La integración contra datos validados comienza cuando el contrato se acuerde y el integrante 1 entregue los datos revisados.

## Qué no significa este estado

Los documentos son artefactos de planificación, no implementación. El repositorio no tiene todavía esqueleto Flutter, datasets descargados/verificados, base SQLite, pruebas, MCP funcional ni pipeline. Esos resultados deben ganarse con trabajo y evidencia posteriores.
