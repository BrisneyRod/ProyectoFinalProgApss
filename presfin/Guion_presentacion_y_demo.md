# Guion de presentación y demo — MarsMatch

**Duración sugerida:** 10–12 minutos, incluida la demo.
**Formato:** exposición oral y demo en vivo; no se grabó un video.
**Presentadores:** Integrante 1 (BrisneyRod) e Integrante 2 (dgakj).

## Antes de exponer

- Instalen y abran la APK v1.0 en un Android o emulador antes de empezar. Dejen la app en **Inicio**.
- Si van a demostrar el uso offline, desactiven Wi-Fi y datos móviles antes de iniciar. Confirmen que la app sigue abierta y que el emulador/dispositivo no muestra conexión. No cambien la red a mitad de la demo.
- Tengan a mano la Release v1.0, el APK y SHA256SUMS.txt, por si preguntan cómo verificaron el artefacto.
- Si la demo falla, usen las capturas de evidencias/ como respaldo y expliquen qué paso iban a mostrar. No inventen el resultado.
- Repartan la voz como guía, pero ambos deben poder explicar el proyecto completo porque la defensa puede incluir preguntas individuales.

## Guion por diapositiva

### 1. MarsMatch — 0:25 | Integrante 1

> Hola, somos el equipo de MarsMatch. Presentamos la investigación y las lecciones que aprendimos al construir una app con ayuda de agentes de código. El proyecto explora datos ambientales de lugares extremos de la Tierra como contexto para hablar de Marte, pero cuidando qué conclusiones sí permiten los datos.

**Transición:** “Primero, este es el alcance que sí logramos entregar.”

### 2. El MVP que sí entregamos — 0:45 | Integrante 2

> La app contiene seis lugares, un catálogo local en SQLite y fichas que muestran variables, unidades, período, fuente y notas. La base está empaquetada con la app, así que estas pantallas consultan datos locales y no necesitan un backend ni conexión para abrir el catálogo.

> Match permite elegir dos lugares, pero en esta versión no calcula similitud ni ordena lugares por parecido. Queremos dejar claro ese límite desde el inicio.

**Transición:** “Ese límite salió directamente de la pregunta de investigación y de revisar las fuentes.”

### 3. La pregunta de investigación — 1:00 | Integrante 1

> La pregunta fue si podíamos asignar un puntaje de semejanza entre un lugar terrestre y Marte con las fuentes disponibles. Para la Tierra revisamos NASA POWER: sus productos representan valores de grilla derivados de modelos meteorológicos o de productos satelitales, según la variable. Para Marte revisamos dos clases de evidencia: el Mars Climate Database, que es salida de un modelo climático, e InSight, con observaciones calibradas de un módulo ubicado en un solo lugar y disponibles durante un período limitado.

> Son fuentes valiosas, pero no son automáticamente equivalentes entre sí. Hay diferencias de cobertura, escala, período y tipo de dato.

### 4. Qué variables podrían compararse — 1:00 | Integrante 1

> Temperatura, presión y viento quedaron como candidatas para un análisis futuro, sujeto a alinear la altura, la agregación temporal, la época del año y la definición exacta de cada variable. En cambio, no tratamos precipitación, humedad relativa y radiación como equivalentes por compartir una etiqueta: en las fuentes revisadas no encontramos una serie y una definición que pudiéramos emparejar de forma defendible.

> No presentamos el catálogo terrestre como mediciones de una estación en cada sitio. La resolución espacial depende del producto y una coordenada no convierte el dato de grilla en una medición puntual.

**Transición:** “Por eso la decisión del equipo fue no fabricar un score.”

### 5. La decisión: no inventar un ranking — 0:50 | Integrante 1

> Para construir una comparación responsable necesitaríamos acordar una referencia marciana, alinear variables, unidades, alturas y períodos, y definir de antemano normalización, datos faltantes, pesos e incertidumbre. Sin eso, un número se vería preciso pero no tendría una interpretación validada.

> Por ahora el MVP informa los datos disponibles y sus límites. El cálculo de equivalencia científica queda fuera de este alcance.

### 6. Vibe coding e ingeniería agentic — 1:00 | Integrante 2

> En este proyecto usamos “vibe coding” para describir un ciclo rápido de pedir código, probarlo a mano y seguir si parece funcionar. Sirve para explorar una idea, pero puede dejar pasar supuestos o fallos.

> Nuestro aprendizaje de ingeniería con agentes fue poner más estructura: dar especificación y contexto, trabajar en cambios pequeños, revisar el diff, correr analizadores y pruebas, y mirar la evidencia de CI antes de integrar. El agente ayudó a producir y revisar cambios; la responsabilidad de comprobarlos siguió siendo humana.

**Transición:** “No es una diferencia abstracta: tenemos ejemplos concretos de errores que sí aparecieron.”

### 7. Tres errores detectados antes de integrar — 0:55 | Integrante 2

> Una prueba asumía que el catálogo se ordenaba por ID, aunque el contrato usaba el nombre visible; corregimos la expectativa. Flutter Analyze encontró una clave duplicada en una fixture Dart y la quitamos. Al principio, pytest no importaba el paquete MCP porque faltaba configurar el empaquetado desde src/; lo configuramos y volvimos a ejecutar las pruebas.

> La lección no es que el agente nunca se equivoque: es que las pruebas y el análisis hicieron visibles esos supuestos antes de integrar.

### 8. Cómo fluye el dato — 0:55 | Integrante 1

> El proceso parte de los CSV de NASA POWER con sus metadatos. Un constructor valida y transforma esos datos en una base SQLite que se empaqueta como asset. La app Flutter consulta la base local mediante un repositorio. En desarrollo, un servidor MCP local puede consultar la misma base en modo de solo lectura; no es un backend de la APK.

> El servidor expone herramientas acotadas para listar lugares, consultar fichas y leer observaciones validadas. No acepta SQL arbitrario ni ofrece escritura, score o ranking.

### 9. Validación de la APK — 0:55 | Integrante 2

> La Release v1.0 tiene un APK cuyo SHA-256 se comparó con el archivo de sumas. La CI ejecutó análisis y pruebas de Flutter, pruebas Python, cobertura, escaneo OSV y compilación/publicación según el workflow.

> Además hicimos una prueba manual en Android 14, API 34, con la red desactivada: Inicio, catálogo y detalle de Arenal cargaron desde SQLite. Eso demuestra ese recorrido offline probado; no significa que cada dispositivo o toda función haya sido validada sin red.

### 10. Lecciones — 0:45 | Ambos

**Integrante 1:**

> Primero, un dato necesita contexto: fuente, escala, unidad y período forman parte de su significado.

**Integrante 2:**

> Segundo, un agente puede equivocarse y esas equivocaciones se pueden detectar con criterios y herramientas. Y tercero, un check verde, un APK publicado y una prueba instalada contestan preguntas diferentes.

**Integrante 1:**

> También aprendimos que reconocer los límites del alcance es parte del trabajo técnico: por eso no mostramos una similitud que todavía no podemos respaldar.

### 11. Demo en vivo y cierre — 2:30 | Integrante 1 opera, ambos explican

**Entrada:**

> Ahora vamos a mostrar el recorrido principal de la app. La prueba offline ya está preparada antes de comenzar.

**Paso A — Inicio (15 s):** mostrar la pantalla y la indicación de que son datos locales.

> Aquí se informa que el catálogo está disponible localmente.

**Paso B — Lugares (30 s):** abrir la pestaña **Lugares** y recorrer los seis sitios sin detenerse en cada uno.

> Estos son los seis sitios incluidos en el MVP.

**Paso C — Ficha de Arenal (40 s):** abrir **Arenal del Chimborazo**. Mostrar nombre, período, variable, unidad, fuente y nota de interpretación. Desplazarse si hace falta.

> La ficha conserva la procedencia y el contexto de cada valor; no queremos que se lea un número sin su unidad, período o fuente.

**Paso D — Match (35 s):** volver y entrar a **Match**. Elegir dos sitios y mostrar que la pantalla conserva sus nombres, sin score ni ranking.

> Match es por ahora un selector visual. No realiza la comparación científica.

**Paso E — cierre de demo (10 s):** volver a Inicio.

> Con esto mostramos el alcance real: explorar los datos disponibles, revisar su contexto y reconocer qué falta validar para una comparación futura.

**Cierre (20 s):**

> Nuestra conclusión es que construir rápido con agentes puede ser útil si el resultado se contrasta con requisitos, pruebas y revisión humana. En MarsMatch, esa misma disciplina también nos llevó a no presentar como científico un puntaje que las fuentes todavía no respaldan. Gracias; estamos listos para sus preguntas.

## Preguntas probables y respuestas cortas

**¿Por qué la app no calcula el Match?**
Porque todavía no hay una referencia y un método aprobados que hagan comparables las fuentes. Falta alinear variables, unidades, alturas, períodos, faltantes, normalización e incertidumbre. El selector no debe confundirse con una comparación científica.

**¿Los datos de NASA POWER son mediciones tomadas en cada lugar?**
No necesariamente. Son productos de grilla; su origen y resolución dependen de la variable. Por eso los describimos como estimaciones/productos de grilla y conservamos la fuente y sus metadatos.

**¿Qué diferencia hay entre MCD e InSight?**
El MCD es una base de climatología producida por un modelo de circulación de Marte. InSight aporta observaciones calibradas desde un módulo en un solo sitio y durante una ventana temporal limitada. No son dos series intercambiables sin procesamiento y justificación.

**¿Qué hace MCP aquí?**
Es el protocolo que permite que un host compatible descubra y llame herramientas del servidor local durante el desarrollo. En este proyecto las herramientas consultan SQLite en modo de solo lectura; el MCP no es un servidor remoto de la app Android.

**¿Cómo limitaron lo que podía hacer el servidor MCP?**
La base se abre con mode=ro, se activa query_only, las consultas son fijas y parametrizadas y las pruebas intentan verificar lectura, entradas y bloqueo de escritura. Las anotaciones de solo lectura ayudan a describir las herramientas al host, pero no sustituyen esos controles.

**¿Qué demuestra la CI verde?**
Demuestra que pasaron los jobs configurados para ese commit. No sustituye la revisión, la descarga y verificación del APK ni la prueba manual en el dispositivo. En nuestro caso registramos esas evidencias por separado.

**¿El Skill demostró que los agentes son mejores?**
No. Observamos que se activó en una sesión nueva y que ayudó a señalar límites de Match y de publicación. La evaluación es cualitativa, autoevaluada y no controlada; no permite afirmar una mejora universal ni causal.

**¿El trabajo está aprobado por el profesor?**
No afirmamos aprobación del profesor. Presentamos el trabajo y las evidencias que el equipo reunió, y dejamos claros los límites del alcance.

## Fuentes principales

Las diapositivas incluyen las fuentes breves en el pie y las referencias completas en las notas del presentador. Para responder preguntas, consultar también:

- NASA POWER, metodología: <https://power.larc.nasa.gov/docs/methodology/> y procesamiento temporal: <https://power.larc.nasa.gov/docs/methodology/data/processing/>.
- NASA POWER, FAQ sobre resolución espacial y diferencias en terreno: <https://power.larc.nasa.gov/docs/faqs/data/>.
- Mars Climate Database v6.2: <https://www-mars.lmd.jussieu.fr/mcd_python/> y explicación del acceso/modelo: <https://www-mars.lmd.jussieu.fr/mars/access>.
- NASA PDS, colección calibrada de presión de InSight: <https://pds.nasa.gov/ds-view/pds/viewCollection.jsp?identifier=urn%3Anasa%3Apds%3Ainsight_ps%3Adata_calibrated&version=15.0>.
- Evidencia específica del proyecto: docs/investigacion.md, docs/bitacora_ia.md, docs/evaluacion_skill.md y docs/evidencia_integracion.md.
