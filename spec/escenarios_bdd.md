# Escenarios BDD — MarsMatch

**Estado:** borrador v0.1; pendiente de acuerdo de ambos integrantes  
**Versión:** 0.1  
**Especificación relacionada:** `spec/spec.md`

Estos escenarios describen el comportamiento observable esperado del MVP. Los datos de prueba deberán usar fixtures identificados como tales; no se presentarán como datos científicos reales.

## Escenario 1: explorar las ubicaciones disponibles

**Dado** que la aplicación está instalada y abierta  
**Cuando** el usuario accede al explorador de ubicaciones  
**Entonces** ve Arenal del Chimborazo, Sierra Negra (Galápagos), Desierto de Atacama, Valle de la Muerte, Cráter Haughton y Valles Secos de McMurdo  
**Y** cada ubicación aparece una sola vez.

## Escenario 2: consultar una ficha ambiental

**Dado** que el catálogo de ubicaciones está visible  
**Cuando** el usuario selecciona una ubicación con datos validados disponibles  
**Entonces** se abre la ficha de esa ubicación  
**Y** se muestran sus variables ambientales disponibles con unidades, período y fuente.

## Escenario 3: regresar al catálogo

**Dado** que el usuario está viendo la ficha de una ubicación  
**Cuando** utiliza la acción de volver  
**Entonces** regresa al catálogo de ubicaciones.

## Escenario 4: consultar datos locales sin conexión

**Dado** que la aplicación ya contiene en almacenamiento local el catálogo y los datos incluidos en la entrega  
**Y** el dispositivo está sin conexión a Internet  
**Cuando** el usuario abre una ubicación  
**Entonces** puede consultar su ficha y los datos locales disponibles.

## Escenario 5: mostrar variable sin datos válidos

**Dado** que una variable no tiene valores válidos para el período de una ubicación  
**Cuando** se presenta su ficha  
**Entonces** la aplicación indica que la variable no está disponible  
**Y** no la reemplaza por cero, por una estimación no documentada ni por un valor inventado.

## Escenario 6: comunicar un fallo de lectura

**Dado** que ocurre un error recuperable al leer los datos locales  
**Cuando** el usuario abre la ficha de una ubicación  
**Entonces** ve un mensaje comprensible  
**Y** puede volver al catálogo o reintentar cuando corresponda  
**Y** la aplicación no se cierra inesperadamente.

## Escenario 7: revisar fuente y limitaciones

**Dado** que el usuario consulta una ficha ambiental  
**Cuando** abre la información de procedencia o límites  
**Entonces** puede identificar la fuente, el período de cobertura y las limitaciones conocidas de los datos mostrados.

## Escenario 8: no mostrar similitud sin respaldo aprobado

**Dado** que todavía no se ha aprobado una referencia marciana y un método de comparación documentados  
**Cuando** el usuario explora las ubicaciones  
**Entonces** la aplicación no presenta porcentajes, puntuaciones ni ranking de similitud con Marte.

## Escenario 9: mostrar similitud tras aprobar investigación (futuro condicionado)

**Dado** que se aprobó una actualización de alcance con fuentes marcianas citadas, variables comparables, método, tratamiento de faltantes y limitaciones  
**Y** existen datos validados para el cálculo  
**Cuando** el usuario consulta una comparación habilitada  
**Entonces** la aplicación muestra el resultado educativo y explica las variables y el método usados  
**Y** comunica que el resultado no certifica equivalencia científica.

Este escenario no autoriza la implementación de la comparación en el MVP actual; requiere aprobar previamente la actualización de la especificación.

## Escenario 10: generar artefacto Android

**Dado** que el código de la versión candidata pasó análisis y pruebas en CI  
**Cuando** se ejecuta el proceso de compilación Android definido por el equipo  
**Entonces** se genera un APK instalable para la versión objetivo documentada.

