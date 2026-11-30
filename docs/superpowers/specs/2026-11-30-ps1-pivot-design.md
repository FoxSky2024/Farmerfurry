# MicroFarmer — giro a low poly PS1 (v2)

Estado: aprobado de palabra por el usuario (mensaje del 2026-11-30). Reemplaza la parte visual y de combate del diseño v1; el resto del bucle de juego no cambia.

## Lo que pidió el usuario
- Juego **low poly estilo PS1**, con estética **neblinosa**.
- **Cartuchos infinitos, de a dos**: dispara dos veces y tarda **3 s** en recargar los otros 2.
- **Monstruos más agresivos**.
- Un **shader permanente de televisor antiguo de tubo** ("barrigón"), siempre activo.

## Qué se conserva del v1
Bucle granja → camino → 3 campos al azar → resultado; cultivo, venta, guardado, mochila, muerte con pérdida, generador de campos, 5 biomas, controles táctiles, gato negro con bufanda roja, título MicroFarmer.

## Decisiones (mías, corregibles)
- **3D real** con cámara cenital inclinada fija. El movimiento y el apuntado ocurren en el plano XZ; la lógica pura sigue usando coordenadas 2D (x, z).
- **Render**: el mundo 3D se dibuja en un SubViewport de baja resolución (≈427×240) y se escala con filtro "nearest". La interfaz táctil va encima a resolución completa. Encima de todo, un shader de CRT.
- **Aspecto PS1**: shader de espacial propio con vértices ajustados a una rejilla, mapeo de textura afín, iluminación por vértice posterizada, texturas pequeñas sin filtrar y niebla calculada en el propio shader (no depende del entorno).
- **Niebla**: color y distancia por bioma (pantano verdoso y espesa, nieve blanca, volcán rojiza…).
- **CRT**: curvatura de barril con bordes redondeados y negros, líneas de barrido, máscara de fósforo, aberración cromática, brillo difuso, viñeta, ruido, parpadeo suave y una barra de interferencia que sube lento, más tramado ordenado y posterizado de color.
- **Modelos**: todos generados por código con primitivas de pocos polígonos (cajas, conos, cilindros de 5–6 lados, esferas de 4 anillos), con colores por vértice y sombreado plano. Sin archivos externos.
- **Munición**: cargador de 2, recarga automática de 3 s al vaciarse (el botón de recargar y los cartuchos de reserva/tienda desaparecen). La mejora de escopeta sigue sumando perdigones.
- **Agresividad**: enemigos detectan desde mucho más lejos, son más rápidos, atacan con más frecuencia y se **lanzan** sobre el gato a corta distancia con un enfriamiento; hay más enemigos por campo.
- Un mismo estilo para granja, campos, personaje, interfaz y pantalla de título.

## No metas
Sonido, animaciones esqueléticas, mapas de luz, sombras proyectadas reales (se usan sombras falsas bajo los personajes).

## Riesgos
- El shader de CRT usa la textura de pantalla; en Compatibility de Android debe funcionar, pero solo está probado aquí bajo Xvfb/OpenGL. Se deja un interruptor para apagarlo si falla en un teléfono concreto.
- Rendimiento en móviles modestos: por eso el 3D va a baja resolución y con pocos polígonos.
- El arte 2D del v1 se elimina.
