# Propuesta del proyecto: MarsMatch

**Nombre:** MarsMatch — Encuentra Marte en la Tierra  
**Curso:** Programación Asistida de Aplicaciones, USFQ, semestre 2026-10  
**Equipo:** dos integrantes  
**Plataforma propuesta:** aplicación móvil Android desarrollada con Flutter y Dart; entrega del MVP como APK.

## Problema

Los datos ambientales de posibles análogos terrestres de Marte están repartidos en fuentes científicas y suelen requerir conocimientos especializados para interpretarlos. Esto dificulta que estudiantes y público general exploren las condiciones de esos lugares y comprendan tanto sus semejanzas como sus diferencias con Marte.

## Solución propuesta

MarsMatch será una aplicación educativa que reúna información ambiental de seis lugares terrestres propuestos como análogos y permita consultar sus características en fichas claras. La aplicación mostrará la procedencia, el período y las limitaciones de los datos. Cuando se valide una referencia marciana y un método reproducible, podrá ofrecer una comparación educativa de similitud ambiental, explicando qué variables intervienen y cómo interpretar el resultado.

El índice, si se implementa, será una herramienta educativa. No certificará que un lugar terrestre sea científicamente equivalente a Marte.

## Usuarios

El MVP está dirigido a estudiantes y público general interesados en explorar Marte y aprender a interpretar datos ambientales, sin requerir formación especializada en ciencias planetarias.

## Alcance inicial del MVP

- Aplicación Flutter para Android, con APK como artefacto de entrega.
- Exploración de seis lugares terrestres: Arenal del Chimborazo, Sierra Negra (Galápagos), Desierto de Atacama, Valle de la Muerte, Cráter Haughton y Valles Secos de McMurdo.
- Ficha por lugar con las variables ambientales disponibles, unidades, período de observación y fuente de datos.
- Presentación comprensible de los datos, con visualizaciones comparativas cuando el alcance y los datos estén definidos.
- Persistencia local y consulta sin conexión con SQLite empaquetado; la elección está implementada y documentada en `docs/arquitectura.md`.
- Sección de fuentes y límites para ayudar al usuario a interpretar la información.
- Comparación con Marte y ranking únicamente si la investigación confirma variables comparables, una referencia adecuada y un método justificable antes de implementarlos.

## Flujo principal propuesto

1. El usuario abre la aplicación y explora la lista de lugares.
2. Selecciona un lugar y consulta su ficha ambiental.
3. Revisa las variables, unidades, período y fuente.
4. Si se valida para el MVP, consulta la comparación educativa con Marte y ve qué variables contribuyen al resultado y cuáles son sus límites.

## Datos y fundamento científico

El material del curso identifica series mensuales de NASA POWER para los seis lugares, con cobertura indicada de 2001 a 2024 y variables como temperatura, precipitación, humedad relativa, radiación solar, índice UV, viento y presión. Los CSV y la base ya están en el repositorio; `docs/validacion_ubicaciones.md` describe sus comprobaciones estructurales, metadatos y límites de representatividad.

Las condiciones de Marte y la selección de variables comparables todavía requieren investigación en fuentes científicas oficiales. No se asumirá que una variable terrestre de NASA POWER representa directamente una medición marciana equivalente. El método, sus pesos y el tratamiento de faltantes deberán documentarse y justificarse antes de presentar puntuaciones.

## Criterios de éxito de la propuesta

- El usuario puede recorrer un flujo completo desde la lista de lugares hasta una ficha ambiental.
- La información mostrada identifica fuente, período y unidades, y no presenta datos sin verificar.
- El MVP funciona en Android y se puede entregar como APK.
- El diseño permite explicar las decisiones, los límites de los datos y, si se incluye, el cálculo de similitud.
- La solución se mantiene acotada y sin servicios de pago.

Los criterios verificables y escenarios Given/When/Then están redactados en `spec/spec.md` y `spec/escenarios_bdd.md`; ambos integrantes revisaron y acordaron esos documentos. El equipo decidió continuar sin aprobación del profesor.

## Fuera de alcance por ahora

- Backend remoto, cuentas o autenticación.
- Chatbot integrado en la aplicación.
- Servicios de pago.
- Afirmaciones de equivalencia científica entre un lugar terrestre y Marte.
- Funcionalidades adicionales que no sean necesarias para el flujo principal del MVP.

## Organización del trabajo

El integrante 1 liderará la investigación y validación de datos, el análisis científico, los modelos y repositorios de datos, el cálculo de similitud si se aprueba, la exploración y detalle de lugares y el servidor MCP. El integrante 2 liderará la experiencia visual, la pantalla de inicio, el ranking y comparador si se validan, gráficos, favoritos, Agent Skill y CI/CD. Ambos definirán conjuntamente el MVP, la especificación, los contratos compartidos, la seguridad, las pruebas, las revisiones y la integración. La asignación podrá ajustarse para mantener una contribución equilibrada.

## Decisiones de alcance y entregables pendientes

- Elegir y citar referencias oficiales para las condiciones ambientales marcianas.
- Determinar qué variables son comparables y a qué escala temporal y espacial.
- Decidir si el índice de similitud y el ranking caben en el MVP después de justificar el método.
- La tarea y evaluación cualitativa del Agent Skill están documentadas; una evaluación independiente no está disponible.
- Confirmar fechas y condiciones de entrega con el aula virtual y el profesor.
- El equipo ya confirmó su acuerdo sobre tema, especificación y BDD; no se obtuvo aprobación del profesor.
