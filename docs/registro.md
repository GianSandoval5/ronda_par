# Ronda Par · Registro de diseño

**21 de diciembre de 2026 · Lima**. Proyecto [GianSandoval5/ronda_par](https://github.com/GianSandoval5/ronda_par). Han transcurrido 34 días desde el día Flutter del 17 de noviembre.

## Qué problema resuelve

En un encuentro de comunidad, las personas suelen volver a conversar con quienes ya conocen. El facilitador puede anunciar las mesas desde un solo teléfono y evitar repetir duplas. Cada ronda tiene una pregunta, una distribución y un cierre explícito. Se usan alias ficticios.

## Fuentes consultadas

- [Impromptu Networking de Liberating Structures](https://www.liberatingstructures.com/impromptu-networking). Referencia para las conversaciones breves en parejas y el cambio de interlocutor.
- [round_robin de Paul Herring](https://github.com/pauljherring/round_robin). Referencia pública sobre calendarios y grupos impares. Aquí se usó la idea matemática de una rueda con una posición fija. El código, las preguntas y el diseño son originales.
- [Archivo de Flutter](https://docs.flutter.dev/install/archive), [índice oficial de Linux](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json) y [Material UI](https://pub.dev/packages/material_ui). SDK estable 3.50.3, Dart 3.14.3. La plantilla de Flutter usa el paquete externo oficial de Material.
- [Accesibilidad de Flutter](https://docs.flutter.dev/ui/accessibility/accessibility-testing) y [Data API de MobileLab](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md).

## Criterios para futuras entregas

Se revisaron el perfil público de GianSandoval5 y las solicitudes recientes, entre ellas Pliego Listo, Ala de Patio, Gramo y Gota, Tinta Clara y Casa en Capas. La combinación reservada para esta fecha es rotación de interlocutores, descansos, reloj de sala y resumen de conexiones. Un temporizador por sí solo no define este proyecto.

## Cómo comprobar la rotación

Para seis personas, las cinco rondas completas tienen tres mesas cada una. Deben aparecer exactamente 15 duplas distintas. Para cinco personas se agrega una posición vacía. En las cinco rondas deben salir diez duplas y cinco descansos diferentes. La prueba parametrizada compara todas las duplas como pares sin orden para cada tamaño permitido.

El orden de entrada determina el programa. El conteo representa asignaciones de rondas cerradas. La app no mide la calidad de la conversación ni registra asistencia.
