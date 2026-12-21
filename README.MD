# Práctica 6 · Un DualShock 4 en realidad mixta

**Guillermo Calleja Crespo** · Dispositivos y Formatos · Universidad de Burgos

He reconstruido por fotogrametría un mando de PS4 con acabado de camuflaje. Al entrar en el salón, el mando aparece sobre la mesa del comedor, a la derecha de la vista inicial. Se puede coger, girar para examinar los detalles y soltar sobre los muebles o el suelo. La ficha que lo acompaña se puede ocultar para verlo de cerca. Aunque la practica indica usar un objeto que mida entre un zapato y una silla, intenté realizar la fotogrametría al principio con una PlayStation y no me lo detectaba nada bien. Por eso decidí utilizar un mando de play4, que me pareció más sencillo para hacer las fotos, después realicé el mayor numero de fotos que pude por si acaso.

## Cómo abrir la experiencia

El proyecto utiliza **Unreal Engine 5.8** para Windows, Meta XR Plugin 1.207.0 y Meta XR Simulator v81. El mapa de inicio y de juego es `L_MR`.

1. Abre `LanzarConSimulador.bat` para entrar directamente en el salón. También puedes abrir `ElegirHabitacion.bat` y pulsar **1** para el salón, **2** para el dormitorio o **3** para la sala de juegos.
2. Para cambiar de habitación, sal de VR Preview, cierra el editor y vuelve a abrir el selector. La habitación debe estar en marcha antes de iniciar la sesión XR.

Si el motor está fuera de la ruta habitual, el lanzador admite la variable `UE_ROOT` y también puede abrir el proyecto mediante la asociación de archivos de Windows. El archivo `.gitignore` excluye binarios y bibliotecas.

## Controles

| Acción | Mando izquierdo | Mando derecho | Teclado |
| --- | --- | --- | --- |
| Coger y soltar | Mantener y soltar el grip | Mantener y soltar el grip | — |
| Volver a la posición inicial | X | A | R o K |
| Mostrar u ocultar la geometría de MRUK | Y | — | H |
| Mostrar u ocultar la ficha del mando | — | B | I |

**Reinicio con teclado en VR Preview.** He comprobado que el mando vuelve a la mesa tanto con **R** como con **K**. Para probarlo, mueve el mando y suéltalo fuera de la mesa. Usa **Alt + Tab** para seleccionar la ventana **Practica6 Preview** de Unreal y pulsa **R** o **K**. Si tienes activa la ventana **Meta XR Simulator**, la tecla **R** eleva el visor, y la tecla K no responde, pero si estas en el VR Preview funcionan ambas teclas, por lo que funcionaria en un entorno VR real.

## Captura y escala

Importé **196 fotografías** en RealityScan. El componente final reúne **187 cámaras alineadas** y 20 puntos de control. Para unir las tomas de ambas caras utilicé referencias reconocibles del mando, como los botones, las empuñaduras y la barra luminosa. Tuve que crear este componente final manualmente ya que el alineamiento inicial me creó 4 componentes con unas 45 fotos cada uno. Lo que creo que dio el problema es que Reality Scan no detectó con mis imagenes la union de la parte de abajo del mando con la de arriba.

| Referencia | Medida física aproximada | Medida en RealityScan |
| --- | ---: | ---: |
| Extremos de la barra luminosa, usada para fijar la escala | 50 mm | 50,008 mm |
| Centros de los botones cruz y triángulo, usados para comprobarla | 25 mm | 26,024 mm |

Como no tenía una regla por casa utilicé como referencia las medidas oficiales de los mandos de ps4. Por eso en mis imagenes no hay referencia de medida.
La segunda medida quedó desactivada como restricción para comprobar la escala de forma independiente. La diferencia es de aproximadamente **1 mm**. En Unreal, el mando mide **15,52 × 11,01 × 5,64 cm**, con la base en Z = 0.

## De la reconstrucción al modelo interactivo

Simplifiqué la malla original y reproyecté el color y las normales sobre el modelo optimizado. El mapa de normales conserva detalles pequeños, como el relieve de los botones, sin tener que dibujar los 17,6 millones de triángulos originales en realidad mixta.

| Malla | Triángulos | Resolución por textura | Screen Size |
| --- | ---: | --- | ---: |
| Original · Model 4 | 17.573.712 | Color 8192 × 8192 | — |
| Optimizada · Model 7 (FBX) | 49.968 | Color y normales 2048 × 2048 | — |
| Unreal · LOD0 | 49.964 | Color y normales 2048 × 2048 | 1,00 |
| Unreal · LOD1 | 24.982 | Color y normales 2048 × 2048 | 0,27 |
| Unreal · LOD2 | 12.490 | Color y normales 2048 × 2048 | 0,12 |
| Unreal · LOD3 | 4.996 | Color y normales 2048 × 2048 | 0,05 |

La malla SM_Relieve tiene cuatro niveles generados en Unreal. Comparten el material `M_Relieve`, con rugosidad de 0,7 y mapa de normales sin sRGB. Nanite está desactivado. El recuento de LOD0 en el editor difiere en cuatro triángulos del FBX de partida.

También se conservan los [cuatro FBX exportados desde RealityScan](Fotogrametria/Lods). Sus texturas de color están incrustadas en cada archivo.

| FBX de RealityScan | Triángulos | Textura de color |
| --- | ---: | ---: |
| LOD0 | 49.968 | 2048 × 2048 |
| LOD1 | 24.982 | 2048 × 2048 |
| LOD2 | 12.490 | 2048 × 2048 |
| LOD3 | 6.244 | 1024 × 1024 |

## Integración en la habitación

- **Passthrough y escena.** `BP_GameModeMR` usa `BP_XRPawnMR`. Al empezar se activa el passthrough persistente. `BP_GestorMR` carga la habitación y reintenta cada tres segundos si falla.
- **Colocación.** El gestor busca los anclajes `FLOOR` y `TABLE`. Calcula la cara superior de la mesa y sitúa el mando medio centímetro por encima para que se apoye por gravedad. Si falta la mesa, el destino es un punto del suelo a 80 cm delante del jugador.
- **Interacción.** `BP_Relieve` utiliza el componente de agarre de la plantilla, una caja de colisión sencilla y la masa de 4 kg indicada en el ejercicio. Al reiniciarse, suelta el objeto, recupera su transformación inicial y anula las velocidades lineal y angular. Si cae más de un metro por debajo del suelo, vuelve automáticamente.

## Mejoras

- **Ficha informativa.** `BP_FichaInfo` sigue al mando a 42 cm de altura y gira en horizontal para que se pueda leer desde diferentes posiciones. Muestra el modelo, su acabado, el número de fotos y los niveles de detalle. Se puede ocultar y carece de colisión.
- **Inspección de la habitación.** Se puede alternar entre el entorno visible por passthrough y la geometría de MRUK durante la partida. Las colisiones se mantienen en ambos casos.
- **Presentación y acceso.** Ajusté la luz direccional a 1 lux y la intensidad del Sky Light a 0,3 para conservar el contraste del camuflaje. El selector permite elegir cualquiera de las tres habitaciones sin editar el lanzador.

## Material de entrega

- [FBX optimizado, texturas PNG y niveles de detalle](Fotogrametria)
- [Nivel, Blueprints, materiales y controles de Unreal](Content/Fotogrametria)
- **Fotografías y malla original** · Pendiente de añadir el enlace de OneDrive con las fotos, el OBJ, su MTL y la textura 8K.

## Comparativa y capturas

| Reconstrucción original | Modelo optimizado |
| --- | --- |
| Model 4 · 17.573.712 triángulos | Model 7 · 49.968 triángulos |
| ![Original en RealityScan](Capturas/Original.png) | ![Optimizado en RealityScan](Capturas/Optimizado.png) |

| Salón con passthrough | Misma sala con la geometría de MRUK |
| --- | --- |
| ![Mando sobre la mesa del salón](Capturas/Salon.png) | ![Geometría de MRUK en el salón](Capturas/Salon-MRUK.png) |

### Segunda habitación

| Sala de juegos con passthrough | Sala de juegos con la geometría de MRUK |
| --- | --- |
| ![Mando en la sala de juegos](Capturas/Segunda-habitacion.png) | ![Geometría de MRUK en la sala de juegos](Capturas/Segunda-habitacion-MRUK.png) |
