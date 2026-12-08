# Evaluacion del Agent Skill - MarsMatch

**Skill:** [marsmatch-delivery-review](../.agents/skills/marsmatch-delivery-review/SKILL.md)  
**Fecha:** 2026-12-07  
**Tipo de evidencia:** primera evaluacion manual por Codex; no es una evaluacion independiente ni una aprobacion academica.

## Proposito y activacion

El Skill estandariza la revision de PRs y preparacion de entrega contra la especificacion y la rubrica. Se guarda en `.agents/skills/`, la carpeta de skills de proyecto de Codex. En esta sesion se cargaron explicitamente sus instrucciones y se aplicaron a una revision real del flujo Match y de la publicacion del APK. La seleccion automatica del Skill al volver a abrir el repo todavia debe comprobarse en una sesion nueva; no se declara como activacion automatica ya demostrada.

## Caso 1 - Match compara los lugares?

**Solicitud de evaluacion:** "La pantalla Match ya esta lista para comparar los lugares?"

| Riesgo de una revision superficial | Revision aplicada en esta sesion |
|---|---|
| El texto anterior del README decia que no habia comparacion; quedarse en el nombre de la pestana tambien podria llevar a afirmar que Match compara datos. | Se inspeccionaron `_MatchPage` y `_PlaceSummary` en `lib/main.dart`: las tarjetas solo muestran el nombre; no consultan variables ni series. CA-10 de `spec/spec.md` condiciona puntajes/ranking a aprobacion cientifica. Se corrigio el README para explicar que Match deja elegir dos lugares, muestra sus nombres y no compara variables; se anadio una prueba widget para el selector. |
| Conclusion sin revisar detalles: "Match esta listo" por tener pestana y selectores. | Veredicto: **Parcial**. El selector visual esta implementado; una comparacion ambiental completa no lo esta y requiere acuerdo de alcance. No se confunde la falta de ranking con un defecto, porque el ranking esta condicionado por la especificacion. |

**Comprobaciones cubiertas con Skill:** (1) revisar comportamiento real y no solo el rotulo; (2) enlazar el comportamiento con CA-10; (3) distinguir selector de comparacion cientifica; (4) identificar cobertura de prueba faltante; (5) evitar afirmar aprobacion que no consta. Resultado manual: 5/5 comprobaciones cubiertas. Puntuacion propia del agente; conviene que Brisney repita la evaluacion de forma independiente.

## Caso 2 - El APK esta publicado para entrega?

**Solicitud de evaluacion:** "Ya generamos el APK; esta lista la entrega final?"

| Riesgo de una revision superficial | Revision aplicada en esta sesion |
|---|---|
| Puede tomarse "APK generado" y CI verde como equivalente a "release publicada". | Se separaron compilacion, artifact de Actions y GitHub Release. Se comprobo que la version de `main` fusionada no tenia tag `v1.0` ni release; el endpoint de GitHub devolvio 404 para `v1.0` y la lista de releases estaba vacia. Esta rama configura subir el APK y publicarlo cuando un tag `v*` pase CI; aun falta un run verde. |
| Veredicto superficial: "Listo, el APK ya se genero". | Veredicto: **Parcial**. La compilacion se reporto completada en PR #3, pero la publicacion desde la nueva CI y el release `v1.0` siguen pendientes hasta ejecutar y revisar el workflow despues de integrar estos cambios. |

**Mejora observada:** el README ahora describe el comportamiento del codigo y su limite, y la cobertura automatizada incluye el selector. El hallazgo se enlazo con CA-10 en vez de proponer un ranking sin sustento. El checklist separa APK compilado, artifact de Actions y release publicada; el workflow de esta rama prepara esos pasos con checksum.

## Alcance de la evaluacion

Es una comparacion cualitativa de riesgos y resultados tras aplicar el procedimiento; no fue un experimento ciego ni una evaluacion independiente. La seleccion automatica en una sesion nueva ya se comprobó; falta una repeticion independiente de Brisney y validar la entrega en un run real de CI y Release.

## Caso 3 - Activacion automatica en una sesion nueva

Se abrió una sesión nueva de Codex CLI en modo de solo lectura y se preguntó por la preparación de entrega, Match y los tres estados del APK, sin invocar el Skill por nombre. Codex anunció que usaría `marsmatch-delivery-review`, inspeccionó el Skill y produjo la tabla de estados esperada. Detectó que Match solo presenta nombres y separó correctamente build, artifact y Release. La evidencia y el límite de conexión de esa sesión están en [`evidencias/skill-activacion-sesion-nueva.md`](../evidencias/skill-activacion-sesion-nueva.md).

## Siguientes pasos de evaluacion

1. Pedir a Brisney que repita uno de los casos y compare el resultado con la tabla anterior; anotar diferencias y ajustar solo si hay un fallo observado.
2. Repetir el caso del APK despues de que CI genere el artifact y tras publicar `v1.0`; guardar enlace al run, artifact, release y checksum.
