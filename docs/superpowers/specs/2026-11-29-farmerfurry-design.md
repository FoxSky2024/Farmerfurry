# Farmerfurry — documento de diseño (v1)

Estado: BORRADOR, pendiente de aprobación del usuario.

## Intención
Un juego nativo de Android, 2.5D, de granja + roguelike con personajes furry. El usuario cultiva, cosecha y vende en una granja segura, y sale por un camino a campos con monstruos que enfrenta con una escopeta. Es un proyecto personal del usuario (FoxSky2024).

Importa que se sienta como un juego hecho con cuidado y no como una demo generada: paleta limitada y coherente, efectos de impacto, textos y nombres propios, arte que se pueda reemplazar por el del usuario.

## Metas
- Bucle jugable completo: granja → camino → campo aleatorio → volver y vender → mejorar.
- Controles táctiles cómodos (horizontal).
- Rendimiento estable en móviles de gama media.
- APK generada por GitHub Actions en el repo.

## No metas (v1)
- Multijugador, tienda de apps, monetización.
- Jefes, historia larga, más de 5 biomas.
- Sonido y música originales (se dejan ganchos; se usan sonidos libres o silencio).

## Anti-metas (fracaso aunque "funcione")
- Que se vea como un prototipo genérico: cuadros de colores planos, textos de plantilla.
- Que perder una run borre la granja.

## Decisiones acordadas con el usuario
- Escenario principal: granja con cultivos al aire libre, cerrada por una valla de madera en un sector cuadrado.
- A la derecha de la granja sale un camino abierto hacia otros campos: con enemigos, con recursos.
- Roguelike: los campos se generan al azar en cada salida. Si mueres pierdes lo que llevabas; la granja y los cultivos quedan como estaban.
- Nativo para Android, motor Godot 4.

## Decisiones mías (el usuario puede cambiarlas)
- Godot 4.3, GDScript, renderer Compatibility (mejor en móviles modestos). Resolución base 1280×720, horizontal.
- Estética 2.5D: vista 3/4 en 2D con orden por profundidad (Y-sort), sombras proyectadas y pequeñas alturas por capas. No 3D real.
- Datos de juego (cultivos, enemigos, biomas, mejoras) en recursos `.tres` / JSON, para ajustarlos sin tocar código.
- Guardado en JSON en `user://`.

## Aproximaciones consideradas
1. **Godot 4 (elegida).** Motor completo, exportación nativa a APK, shaders de xprite compatibles. Contra: no se puede ejecutar aquí; las pruebas dependen de la build en GitHub Actions y del teléfono del usuario.
2. **Rust (macroquad/Bevy).** Nativo y afín al gusto del usuario; contra: hay que construir editor, animación y UI a mano; Bevy en Android es más frágil.
3. **Web + Capacitor.** Descartada: el usuario quiere un juego nativo.

## Diseño del juego

### Bucle principal
1. **Granja**: labrar, sembrar, regar, esperar días, cosechar, vender en la caja de venta, comprar semillas/cartuchos/mejoras.
2. **Salida**: por la puerta de la valla (lado derecho) se toma el camino. Cada salida es 1 día.
3. **Expedición**: 3 campos seguidos generados al azar. En cada uno: enemigos, nodos de recursos, salida a la derecha. Al final, se vuelve a casa.
4. **Muerte**: se pierde la mochila (lo recogido en la expedición). Se mantiene dinero guardado, granja, herramientas y mejoras. El día avanza.

### Granja
Terreno cuadrado con valla de madera y puerta a la derecha. Parcelas de tierra en cuadrícula. Casa, caja de venta, cofre. Los enemigos no entran.

### Cultivos
Ciclo por días de expedición: sembrar → crece (etapas visibles) → cosechar. Riego acelera. Cada cultivo: tiempo, precio de venta, estación/bioma de origen para semillas especiales. v1: 5–6 cultivos.

### Combate
- Escopeta de perdigones en abanico, alcance corto, retroceso, cartuchos limitados y recarga.
- Ayuda de apuntado al enemigo más cercano en el cono frontal.
- Joystick virtual izquierdo; botones de disparo, recarga e interactuar a la derecha.
- 3–4 tipos de enemigo por bioma, más una variante élite.
- Vida del jugador en corazones; golpes con parpadeo y retroceso.

### Campos y biomas (generación)
Cada campo se arma con una semilla: tamaño, obstáculos, grupos de enemigos, nodos de recursos, salida. Biomas v1: pradera, pantano, desierto, nieve, volcán. Cada bioma cambia paleta, enemigos y recursos.

### Efectos de clima (xprite-phase)
- La librería original (TypeScript, depende de `@xprite/lighter`, que no viene en el zip) calcula mapas de fase. Los shaders de Godot que trae (`phase_surface`, `phase_water`) consumen esos mapas.
- v1: se usan los shaders y presets de Godot para nieve, lluvia, arena, musgo y ceniza como tinte y partículas, con mapas generados fuera de línea o aproximados. Los mapas reales de xprite se generan en una máquina con red (`npm`) con un script y se guardan como texturas. Pendiente de confirmar viabilidad cuando haya acceso a red.

### Arte
- Marcadores de posición generados por script (Python/PIL) con una paleta fija, listos para reemplazar.
- El usuario puede aportar sprites propios o paquetes CC0 (p. ej. Tiny Swords); el juego los carga por nombre sin cambiar código.

### Construcción y pruebas
- `.github/workflows/android.yml`: exporta una APK de depuración con Godot headless y la sube como artefacto.
- Lógica (cultivo, generación, inventario, guardado) en scripts sin dependencias de escena, para poder probarla.
- Riesgo asumido: no se puede ejecutar Godot en esta sesión; la primera build probablemente necesite arreglos con los errores que reporte el usuario.

## Hitos
1. Proyecto Godot base + CI que produce APK; personaje que camina por la granja con la valla.
2. Bucle de cultivo y venta, guardado.
3. Camino, campo generado, escopeta y enemigos básicos.
4. Expediciones de 3 campos, mochila, muerte con pérdida, mejoras.
5. Biomas, clima y pulido (efectos, UI, sonido).

## Lo que queda al constructor
Números de balance, nombres de enemigos y cultivos, detalles de UI, estructura exacta de carpetas.

## Preguntas abiertas para el usuario
- ¿Aportarás arte propio o usamos marcadores de posición y paquetes CC0?

## Resuelto
- Título en pantalla: **MicroFarmer** (el repositorio se llama Farmerfurry).
- Protagonista: gato negro bípedo con una bufanda roja. La bufanda es el único toque de color fuerte del personaje y puede ondear al moverse y al disparar.
