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
Solo existe la granja (siempre de noche). Herramientas en el granero: azada (arar), hoz (pasto), pico (rocas), hacha (árboles). Las expediciones y monstruos se quitaron por ahora.

## Ronda 7
- Mochila: se abre/cierra con su boton (o I) y con la X; muestra cultivos, materiales, panales y semillas; toca un objeto y usa Poner/Tirar, o arrastralo fuera.
- Parcelas: compra tierra en las 4 direcciones junto a tu campo; cuesta mas entre mas lejos del centro.
- Luciernagas, mas niebla y cuervos que se comen los cultivos maduros: espantalos con la escopeta.
