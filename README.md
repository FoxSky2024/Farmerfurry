# MicroFarmer

Roguelike 3D low poly (estética PS1, niebla y pantalla de tubo CRT) de granja para Android, hecho con Godot 4.3.
Un gato negro con bufanda roja cultiva, cosecha y vende en su granja, y sale por el camino a campos llenos de monstruos con su escopeta.

- Diseño: `docs/superpowers/specs/2026-11-29-farmerfurry-design.md`
- Plan: `docs/superpowers/plans/2026-11-29-microfarmer.md`
- Pruebas: `godot --headless --path . --script tests/run_all.gd`
- APK: la genera GitHub Actions en cada push (artefacto `MicroFarmer-apk`).
- Diseño del giro PS1: `docs/superpowers/specs/2026-11-30-ps1-pivot-design.md`
- Arte: todo se genera por código (modelos en `scripts/gfx/models.gd`, texturas en `ps1_textures.gd`), listo para reemplazar por arte propio.
- Shaders: `shaders/ps1.gdshader` (vértices ajustados a rejilla, textura afín, niebla) y `shaders/crt.gdshader` (TV de tubo). F2 apaga o enciende el CRT en PC.
- Escopeta: cartuchos infinitos, cargador de 2 y 3 s de recarga automática al vaciarlo.

## Créditos
- Gradación de color por rampas (`shaders/lut_grade.gdshader`): inspirada en [LutLight2D](https://github.com/NullTale/LutLight2D) de NullTale (MIT). Reescrita para Godot como rampa de luminosidad sobre la vista del mundo.
- Fuente pixelada: generada con `tools/gen_font.py` (sin dependencias de terceros). Iconos: mapas de bits en `scripts/ui/ui.gd`.

## Estado actual
Granja con atardecer eterno y un bosque explorable (único bioma) al que se sale por la puerta del sur. Herramientas en el granero: azada (arar), hoz (pasto), pico (rocas), hacha (árboles). En el bosque hay monstruos (moco, lobo, hongo), botín y la escopeta en mano; si te derriban pierdes lo de esa salida.

## Ronda 7
- Mochila: se abre/cierra con su boton (o I) y con la X; muestra cultivos, materiales, panales y semillas; toca un objeto y usa Poner/Tirar, o arrastralo fuera.
- Luciernagas, mas niebla y cuervos que se comen los cultivos maduros: espantalos con la escopeta.

## Ronda 8
- Se quito la compra de parcelas (el campo vuelve a ser el bloque de 24).
- Bosque explorable (`scripts/farm3d/forest.gd`, generador `scripts/world/forest_gen.gd`, viaje `scripts/farm/trip.gd`), con fundido entre escenas en `scripts/main.gd`.
- Atardecer permanente (`DayCycle.SUNSET_CLOCK`), rampa de color calida, mira blanca.
- Particulas nuevas: `scripts/gfx/fx3d.gd` (rafagas: polvo, chispas, plumas...), luciernagas con halo, polvo dorado y hojas, salpicaduras de lluvia, polvo al caminar, polen de panal.
- Titulo: plano de la granja visto desde arriba, sin personaje.

## Ronda 9
- Cuervos decorativos posados en el espantapajaros; solo queda el slime, que salta con marcador rojo de aterrizaje.
- Voltereta esquivadora (Shift/C o boton), con fotogramas de invulnerabilidad.
- Lluvia con salpicaduras y ondas, inicio/fin suaves; mariposas; abejas que buscan flores y vuelven al panal; miel en los panales.
- Ajustes (engranaje): CRT, posicion/tamano de botones, graficos y 3 shaders (resplandor, miniatura, contorno). Se guardan en `user://settings.cfg`.

## Ronda 10
- Herramientas dentro de la mochila (Equipar), caña y pesca estilo Stardew en estanques con agua que refleja luz y sombras.
- Mundo abierto: la valla tiene cuatro puertas y fuera hay un mapa grande con arboles, rocas y cesped que se recolectan con las herramientas, estanques, slimes y cesped corto. Ya no hay pantalla de bosque aparte; lo recogido fuera se pierde si te derriban antes de volver a la granja.
- Parry (Shift/C o botón escudo): pulsar casi a la vez del golpe lo anula y da una bala azul de más daño.
