# Propuesta de alcance del MVP — MarsMatch

**Estado:** borrador para revisión de ambos integrantes. El equipo continuará sin aprobación del profesor.
**Versión:** 0.1
**Fecha:** 2026-12-02
**Relacionado con:** `docs/propuesta.md`, `spec/spec.md`, `spec/escenarios_bdd.md`

> Este documento propone un alcance para conversar. No reemplaza ni modifica la especificación vigente hasta que ambos integrantes acuerden los cambios y se registre la aprobación académica correspondiente.

## 1. Objetivo del MVP

Crear una aplicación educativa para Android que permita explorar seis lugares terrestres propuestos como análogos de Marte y consultar datos ambientales verificados, sus fuentes y sus limitaciones. La aplicación debe funcionar sin conexión con los datos incluidos localmente y producir un APK instalable.

La aplicación no afirmará que un lugar terrestre sea científicamente equivalente a Marte.

## 2. Funcionalidades incluidas en esta propuesta

1. **Inicio y navegación:** una pantalla inicial desde la que se pueda abrir el catálogo.
2. **Catálogo:** mostrar una sola vez cada lugar acordado:
   - Arenal del Chimborazo
   - Sierra Negra, Galápagos
   - Desierto de Atacama
   - Valle de la Muerte
   - Cráter Haughton
   - Valles Secos de McMurdo
3. **Ficha por lugar:** presentar las variables ambientales que hayan sido validadas, con nombre legible, unidad, período y fuente.
4. **Procedencia y límites:** permitir consultar la fuente, la cobertura temporal y las limitaciones relevantes de los datos.
5. **Uso sin conexión:** permitir consultar el catálogo y los datos empaquetados localmente sin Internet.
6. **Estados de interfaz:** mostrar carga, información disponible, datos no disponibles y errores recuperables con mensajes comprensibles.
7. **Entrega:** generar un APK instalable para Android.

La interfaz mostrará datos reales solo cuando el integrante responsable de los datos haya confirmado su validez y procedencia. Los datos temporales de diseño o pruebas se identificarán claramente como ficticios.

## 3. Fuera del alcance inicial

- Backend remoto, cuentas de usuario o autenticación.
- Chatbot dentro de la aplicación o servicios de pago.
- Afirmar que un lugar terrestre es equivalente a Marte.
- Mostrar porcentajes, puntuaciones, similitud o ranking de Marte sin una actualización aprobada de la especificación y un método respaldado por investigación.

## 4. Decisiones que el equipo debe confirmar

- Si se incluirán gráficos descriptivos de los datos terrestres en el MVP y cuáles serán.
- Si los favoritos forman parte de la entrega inicial. Aparecen en la división de tareas, pero no están definidos como requisito funcional en la especificación actual.
- Cómo se almacenarán los datos locales: base SQLite empaquetada, carga inicial u otra opción documentada.
- Qué período o resumen temporal verá el usuario en cada ficha, según los datos que se validen.
- Versión mínima de Android y dispositivo o emulador para comprobar el APK.
- Qué tarea repetida realizará el Agent Skill y cómo se evaluará; es un entregable del curso, no una función de la app.

## 5. Flujo principal propuesto

1. El usuario abre MarsMatch.
2. Entra al catálogo y selecciona uno de los seis lugares.
3. Consulta la ficha con las variables disponibles, unidades y período.
4. Abre la información de fuentes y limitaciones.
5. Regresa al catálogo.

## 6. Criterios de aceptación propuestos

- El catálogo presenta exactamente los seis lugares acordados, sin duplicados.
- El usuario puede abrir una ficha y regresar al catálogo.
- Cada dato ambiental visible tiene unidad, período y fuente trazable.
- Los datos ausentes se identifican como no disponibles; nunca se reemplazan por cero o valores inventados.
- El catálogo y los datos incluidos localmente se pueden consultar sin Internet.
- La interfaz comunica errores recuperables sin cerrarse inesperadamente.
- El APK se puede instalar en el dispositivo o emulador definido por el equipo.
- No se muestran puntuaciones ni rankings de similitud hasta aprobar la investigación y la actualización de alcance.

## 7. Reparto de trabajo propuesto

- **Integrante 1:** validación y procedencia de datos, modelos y acceso a datos, coordinando los campos que consumirá la interfaz.
- **Integrante 2:** lenguaje visual, pantalla inicial, componentes y presentación de estados; favoritos si el equipo acuerda incluirlos; pruebas de UI, CI/CD y Agent Skill según los acuerdos del equipo.
- **Ambos:** aprobar alcance, escenarios, contratos, arquitectura, integración y cambios posteriores.

El reparto no cambia los contratos de datos por sí solo. Cualquier cambio en los campos compartidos debe acordarse antes de integrar ambas partes.

## 8. Revisión pendiente

- [ ] Integrante 1 revisa esta propuesta.
- [ ] Integrante 2 revisa esta propuesta.
- [ ] Ambos acuerdan los puntos abiertos y actualizan la especificación y los escenarios BDD.
- [ ] Ambos integrantes acuerdan que el alcance cumple los requisitos disponibles de la clase.
- La aprobación del profesor no se obtuvo; el equipo continuará sin presentarla como requisito cumplido.
