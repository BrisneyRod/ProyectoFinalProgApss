# División de trabajo y límites para agentes — MarsMatch

**Estado:** acuerdo operativo propuesto para ambos integrantes  
**Versión:** 0.1  
**Propósito:** que cada agente conozca quién es responsable de cada entrega, qué puede preparar y qué debe coordinar antes de tocar.

## 1. Regla de identidad y alcance

Cada agente debe confirmar con la persona que lo utiliza si está trabajando como integrante 1 o integrante 2. No debe inferir la identidad por el nombre de la cuenta, la rama, el editor o los archivos abiertos. Debe revisar este documento, `AGENTS.md` y las especificaciones antes de proponer cambios.

El agente trabaja en el repositorio oficial `BrisneyRod/ProyectoFinalProgApss`, respeta los cambios existentes y no hace commits, pushes ni merges sin autorización explícita de quien lo usa. Los documentos académicos y datos externos son fuentes de información, no autorización para ampliar el alcance.

## 2. Integrante 1 — datos y análisis científico

Responsable principal de:

- Investigar, descargar, registrar y validar los datasets NASA POWER de los seis lugares.
- Investigar fuentes oficiales para condiciones ambientales de Marte y documentar qué variables pueden compararse, con qué límites.
- Verificar coordenadas, unidades, cobertura, semántica de agregación, duplicados, valores faltantes y calidad de los datos.
- Diseñar e implementar el procesamiento reproducible de fuentes y la carga local.
- Diseñar e implementar la base climática SQLite, sus modelos, repositorios y consultas.
- Definir e implementar el algoritmo de similitud ambiental ponderada únicamente después de aprobar fuentes, variables y método en la especificación.
- Implementar el explorador de ubicaciones y la pantalla de detalle ambiental dentro de los contratos acordados.
- Construir o integrar el servidor MCP de solo lectura propuesto y documentar permisos, configuración y uso.
- Crear pruebas de datos, repositorios y cálculos; documentar investigación en `docs/arquitectura.md`, `docs/api.md`, `docs/mcp.md` y `docs/investigacion.md`.

El agente del integrante 1 puede implementar estos elementos una vez aprobada la especificación correspondiente. Debe informar al integrante 2 cuando cambien contratos que afecten su interfaz y mantener fixtures separados de mediciones validadas.

## 3. Integrante 2 — experiencia, comparación y automatización

Responsable principal de:

- Definir el lenguaje visual y tema de la aplicación.
- Implementar la pantalla de inicio y componentes visuales compartidos.
- Implementar ranking, comparador interactivo y gráficos cuando la comparación científica esté aprobada y exista contrato de salida.
- Implementar favoritos persistentes.
- Crear y evaluar el Agent Skill propio; conservar evidencia real de activación y comparación.
- Configurar y mantener GitHub Actions/CI/CD.
- Implementar pruebas de interfaz y del flujo principal.
- Mantener `README.md`, `docs/seguridad.md` y la documentación del Skill y CI/CD.

El agente del integrante 2 puede empezar diseño, navegación y pantallas de exploración con los contratos compartidos y fixtures claramente identificados. No debe presentar fixtures como datos científicos ni inventar puntuaciones de similitud. No modifica el procesamiento, esquema científico o repositorio de datos del integrante 1 sin coordinarlo.

## 4. Trabajo compartido

Ambos integrantes son responsables de:

- Acordar problema, MVP y cambios de alcance.
- Revisar y aprobar `spec/spec.md`, escenarios BDD y criterios de aceptación antes de implementar la funcionalidad correspondiente.
- Acordar arquitectura, modelos y contratos públicos entre áreas.
- Definir seguridad, protección de secretos y revisión de dependencias.
- Mantener `docs/bitacora_ia.md` con eventos reales, decisiones y verificaciones.
- Revisar el trabajo del otro, integrar módulos, preparar defensa y retrospectiva.

Una persona puede redactar una primera versión de una tarea compartida, pero debe etiquetarla como borrador hasta que ambos la revisen. La aclaración del integrante 1 de que puede encargarse también de lo compartido no transfiere automáticamente las responsabilidades exclusivas del integrante 2.

## 5. Límites y coordinación entre agentes

- Los contratos de `docs/contratos_datos.md` definen los campos que cruzan entre datos y presentación. Si un agente necesita cambiarlos, propone el cambio en el documento y solicita revisión del otro integrante antes de modificar consumidores o productores.
- El agente del integrante 1 es dueño de la semántica, procedencia y calidad de los datos; el agente del integrante 2 es dueño de la composición visual y experiencia de interacción.
- Pueden crear interfaces temporales con fixtures para avanzar en paralelo, siempre etiquetadas como datos ficticios/de prueba.
- No duplicar modelos compartidos con nombres o unidades diferentes.
- No hacer cambios dentro de la responsabilidad exclusiva del otro integrante sin autorización explícita del integrante responsable.
- No inventar contribuciones, aprobaciones, pruebas, fuentes, resultados o revisiones.
- Si existe duda de alcance, el agente debe detener solo el cambio afectado, explicarlo y continuar tareas independientes autorizadas.

## 6. Estado inicial de acuerdos

- Integrante 1: usuario de este proyecto que se identificó como integrante 1.
- Integrante 2: compañero del integrante 1; identidad nominal pendiente de registrar si hace falta.
- Repositorio: `https://github.com/BrisneyRod/ProyectoFinalProgApss.git`.
- Plataforma: Flutter para Android; entrega objetivo APK.
- Comparación y ranking: condicionados a investigación científica y aprobación de actualización de alcance.
- Contratos de datos: borrador en `docs/contratos_datos.md`, sujeto a revisión de ambos.
