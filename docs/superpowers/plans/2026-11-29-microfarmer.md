# MicroFarmer Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Un roguelike 2.5D de granja para Android (gato negro bípedo con bufanda roja) hecho en Godot 4, con arte provisional.

**Architecture:** La lógica (cultivos, generación de campos, escopeta, inventario, guardado) vive en scripts puros `RefCounted` sin escenas, probados con un runner headless. Las escenas solo conectan esa lógica con nodos, entrada táctil y dibujo. Los datos (cultivos, enemigos, biomas) están en JSON bajo `data/`.

**Tech Stack:** Godot 4.3, GDScript, renderer Compatibility, Python+PIL solo para generar arte provisional, GitHub Actions para exportar la APK.

**Spec:** `docs/superpowers/specs/2026-11-29-farmerfurry-design.md`

## Global Constraints

- Motor Godot 4.3, solo GDScript, sin plugins ni dependencias externas.
- Renderer `gl_compatibility`; resolución base 1280×720, orientación horizontal.
- Título en pantalla: `MicroFarmer`. Repo: `Farmerfurry`.
- Protagonista: gato negro bípedo con bufanda roja (único color fuerte del personaje).
- Guardado en JSON en `user://save.json`.
- Muerte: se pierde la mochila; se conservan granja, dinero, herramientas y mejoras.
- Una expedición = 1 día = 3 campos generados al azar; biomas: pradera, pantano, desierto, nieve, volcán.
- Arte provisional con una paleta fija de `tools/palette.py`; los sprites se cargan por nombre desde `assets/sprites/`.
- Sin textos genéricos de plantilla en la interfaz; textos en español.
- Los enemigos no entran a la granja.
- No se puede ejecutar Godot en la sesión de desarrollo: las pruebas corren en GitHub Actions.

## Review Focus

1. Archivo de guardado ausente o corrupto: arrancar con partida nueva, sin cerrar el juego.
2. Disparar con 0 cartuchos: no dispara, muestra aviso y no resta cartuchos negativos.
3. Mochila llena al recoger recurso: el recurso se queda en el suelo, no se pierde ni sobrescribe.
4. Generador de campos: misma semilla da el mismo campo y la salida siempre es alcanzable desde la entrada.
5. Multitoque: mover el joystick y pulsar disparo a la vez funciona.
6. Pausar o cerrar la app a mitad de expedición: no duplica ni pierde la mochila al volver.

---

### Task 1: Esqueleto del proyecto, runner de pruebas y CI

**Files:**
- Create: `project.godot`, `export_presets.cfg`, `.gitignore`, `README.md` (reemplaza), `tests/run_all.gd`, `tests/test_smoke.gd`, `.github/workflows/android.yml`

**Interfaces:**
- Produces: `tests/run_all.gd` (extiende `SceneTree`) que carga todo `tests/test_*.gd`, ejecuta sus métodos `test_*`, imprime `PASS/FAIL` por método y sale con código 1 si algo falla. Convención: cada archivo de prueba `extends RefCounted` y usa `assert_eq(a, b, msg)` heredado de `tests/test_base.gd` (`class_name TestBase`, método `assert_eq(actual, expected, msg: String)` que registra fallos en `failures: Array[String]`).

- [ ] **Step 1: Escribir `tests/test_smoke.gd` con `test_runner_works` que hace `assert_eq(1 + 1, 2, "suma")`.**
- [ ] **Step 2: Implementar `tests/test_base.gd` y `tests/run_all.gd`.**
- [ ] **Step 3: Crear `project.godot` (nombre `MicroFarmer`, 1280×720, `stretch_mode="canvas_items"`, orientación horizontal, renderer compatibility, autoloads añadidos en tareas posteriores) y `export_presets.cfg` con preset "Android" (APK debug, paquete `com.foxsky.microfarmer`).**
- [ ] **Step 4: Crear `android.yml`: usa la imagen `barichello/godot-ci:4.3`, ejecuta `godot --headless --path . --script tests/run_all.gd`, luego exporta con `godot --headless --export-debug "Android"` y sube `build/MicroFarmer.apk` como artefacto. Si no hay keystore de depuración, el paso la genera con `keytool`.**
- [ ] **Step 5: Verificación (en GitHub Actions tras subir):** el job de pruebas muestra `PASS test_smoke.test_runner_works` y el artefacto APK existe.
- [ ] **Step 6: Commit** `chore: esqueleto Godot, pruebas y CI de APK`

### Task 2: Arte provisional

**Files:**
- Create: `tools/palette.py`, `tools/gen_art.py`, `assets/sprites/*.png`

**Interfaces:**
- Produces: PNGs de píxel art provisional con nombres fijos que el juego carga: `cat_{idle,walk}_{0..3}.png` (gato negro con bufanda roja, 32×32), `tile_{grass,dirt,tilled,path,fence_h,fence_v,gate}.png` (32×32), `crop_{carrot,potato,pumpkin,beet,corn}_{0..3}.png`, `enemy_{slime,wolf,mushroom,scorpion,ember}.png`, `item_{shell,wood,stone,herb,crystal}.png`, `fx_pellet.png`. Paleta única de 16 colores definida en `palette.py`.

- [ ] **Step 1: Escribir `tests/test_assets.gd` con `test_required_sprites_exist` que verifica con `FileAccess.file_exists` cada nombre listado arriba.**
- [ ] **Step 2: Implementar `gen_art.py` (PIL, dibujo píxel a píxel con la paleta; el gato con ojos claros y bufanda `#c0392b`).**
- [ ] **Step 3: Ejecutar `python3 tools/gen_art.py`; confirmar que genera todos los archivos sin error y que cada PNG usa solo colores de la paleta.**
- [ ] **Step 4: Commit** `feat: arte provisional generado por script`

### Task 3: Datos de juego y guardado

**Files:**
- Create: `data/crops.json`, `data/enemies.json`, `data/biomes.json`, `scripts/core/game_data.gd`, `scripts/core/save_game.gd`, `scripts/core/game_state.gd`
- Test: `tests/test_save.gd`

**Interfaces:**
- Produces:
  - `GameData` (autoload): `crops: Dictionary`, `enemies: Dictionary`, `biomes: Dictionary` cargados de JSON; `func get_crop(id: String) -> Dictionary` (campos `grow_days:int`, `sell_price:int`, `seed_price:int`).
  - `SaveGame` (`RefCounted`): `static func serialize(state: Dictionary) -> String`, `static func parse(text: String) -> Dictionary` (devuelve estado nuevo por defecto si el texto es vacío o inválido), `static func default_state() -> Dictionary`.
  - `GameState` (autoload): `var state: Dictionary` con claves `day:int`, `money:int`, `seeds:Dictionary`, `plots:Array`, `shotgun_level:int`; `func save()`, `func load()`, rutas `user://save.json`.

- [ ] **Step 1: Escribir pruebas:** `test_roundtrip_preserves_state` (serializar y parsear devuelve igual), `test_corrupt_text_gives_default` (`parse("{no json")` == `default_state()`), `test_empty_text_gives_default`, `test_default_has_day_1_and_money_0`.
- [ ] **Step 2: Implementar `SaveGame` y `default_state()` con 5 cultivos en `crops.json` (zanahoria 2 días, papa 3, calabaza 5, remolacha 3, maíz 4) y precios.**
- [ ] **Step 3: Implementar `GameState` con guardado atómico (escribe a `save.tmp` y renombra).**
- [ ] **Step 4: Verificar en CI: las 4 pruebas pasan.**
- [ ] **Step 5: Commit** `feat: datos de juego y guardado`

### Task 4: Lógica de cultivo

**Files:**
- Create: `scripts/farm/crop_logic.gd`
- Test: `tests/test_crops.gd`

**Interfaces:**
- Consumes: `GameData.get_crop`.
- Produces: `CropLogic` (`RefCounted`) con funciones estáticas sobre un diccionario de parcela `{state:"empty"|"tilled"|"planted"|"ready", crop:String, age:int, watered:bool}`:
  - `till(plot) -> Dictionary`, `plant(plot, crop_id:String) -> Dictionary` (solo si `tilled`), `water(plot) -> Dictionary`, `advance_day(plot) -> Dictionary` (suma 1 de edad, 2 si estaba regada; limpia `watered`; pasa a `ready` al llegar a `grow_days`), `harvest(plot) -> Dictionary` y `sell_value(crop_id:String, qty:int) -> int`.

- [ ] **Step 1: Escribir pruebas:** `test_plant_requires_tilled`, `test_advance_grows_one_day`, `test_watered_grows_double`, `test_ready_after_grow_days` (zanahoria, 2 días), `test_harvest_resets_to_tilled`, `test_advance_day_on_empty_does_nothing`, `test_sell_value_multiplies_price`.
- [ ] **Step 2: Implementar `CropLogic`; las funciones devuelven una copia nueva, sin mutar la original.**
- [ ] **Step 3: Verificar en CI: pasan.**
- [ ] **Step 4: Commit** `feat: lógica de cultivo`

### Task 5: Granja, jugador y controles táctiles

**Files:**
- Create: `scenes/farm/farm.tscn`, `scenes/player/player.tscn`, `scripts/player/player.gd`, `scenes/ui/virtual_joystick.tscn`, `scripts/ui/virtual_joystick.gd`, `scenes/ui/hud.tscn`, `scripts/ui/hud.gd`, `scripts/farm/farm.gd`

**Interfaces:**
- Produces: `VirtualJoystick` con señal `moved(direction: Vector2)` y `released`; solo responde al dedo que lo tocó primero (`event.index`). `Player` (`CharacterBody2D`) con `speed = 90.0`, `func set_move_input(v: Vector2)`, animación `idle/walk`, bufanda que se inclina según la velocidad. `Farm` coloca la cuadrícula de parcelas (6×4, de `plots` en `GameState`), la valla de madera alrededor y la puerta a la derecha; los nodos usan `y_sort_enabled = true` y sombra bajo cada personaje. Botones táctiles: `Interactuar`, `Disparar`, `Recargar` en el HUD.

- [ ] **Step 1: Escribir `tests/test_joystick.gd` con `test_vector_is_clamped_to_unit_length` y `test_ignores_second_finger`, usando una función estática `VirtualJoystick.compute_vector(center: Vector2, touch: Vector2, radius: float) -> Vector2`.**
- [ ] **Step 2: Implementar esa función y el nodo del joystick con multitoque por `index`.**
- [ ] **Step 3: Crear la escena de granja: césped, valla cerrada excepto la puerta a la derecha, casa, caja de venta, cofre y el gato. El gato no puede cruzar la valla (colisiones).**
- [ ] **Step 4: Verificación manual en el teléfono con la APK:** el gato camina con el joystick, no atraviesa la valla y sale por la puerta.
- [ ] **Step 5: Commit** `feat: granja jugable con controles táctiles`

### Task 6: Interacción de cultivo y venta

**Files:**
- Create: `scripts/farm/farm_interaction.gd`, `scenes/ui/shop.tscn`, `scripts/ui/shop.gd`
- Modify: `scripts/farm/farm.gd`
- Test: `tests/test_economy.gd`

**Interfaces:**
- Consumes: `CropLogic`, `GameState.state`.
- Produces: `Economy` (`RefCounted`): `static func buy_seed(state, crop_id) -> Dictionary` (falla sin dinero suficiente; devuelve estado sin cambios), `static func sell_all(state, inventory: Dictionary) -> Dictionary`.
  El botón `Interactuar` actúa sobre la parcela más cercana frente al gato: labra → siembra la semilla seleccionada → riega → cosecha.

- [ ] **Step 1: Escribir pruebas:** `test_buy_seed_deducts_money`, `test_buy_seed_without_money_changes_nothing`, `test_sell_all_adds_money_and_empties_inventory`.
- [ ] **Step 2: Implementar `Economy`.**
- [ ] **Step 3: Implementar la interacción y la tienda (caja de venta y compra de semillas).**
- [ ] **Step 4: Verificar en CI las pruebas; manual: sembrar, regar, cosechar y vender en el teléfono.**
- [ ] **Step 5: Commit** `feat: cultivo y venta`

### Task 7: Generador de campos

**Files:**
- Create: `scripts/world/field_gen.gd`
- Test: `tests/test_field_gen.gd`

**Interfaces:**
- Produces: `FieldGen` (`RefCounted`): `static func generate(seed_value: int, biome_id: String, size: Vector2i = Vector2i(40, 22)) -> Dictionary` con `{cells:Array (0 libre, 1 obstáculo), entrance:Vector2i, exit:Vector2i, enemies:Array[{type,pos}], nodes:Array[{item,pos}]}`; `static func is_reachable(field: Dictionary) -> bool` (búsqueda en anchura de entrada a salida).

- [ ] **Step 1: Escribir pruebas:** `test_same_seed_same_field`, `test_different_seeds_differ`, `test_exit_reachable_for_1000_seeds`, `test_enemies_not_on_obstacles`, `test_entrance_left_exit_right`.
- [ ] **Step 2: Implementar con `RandomNumberGenerator` sembrado, ruido simple de obstáculos y un camino garantizado entre entrada (izquierda) y salida (derecha).**
- [ ] **Step 3: Verificar en CI: pasan.**
- [ ] **Step 4: Commit** `feat: generador de campos`

### Task 8: Escopeta y enemigos

**Files:**
- Create: `scripts/combat/shotgun.gd`, `scripts/combat/enemy_ai.gd`, `scenes/combat/enemy.tscn`, `scripts/combat/enemy.gd`, `scenes/combat/pellet.tscn`
- Test: `tests/test_combat.gd`

**Interfaces:**
- Produces: `ShotgunLogic` (`RefCounted`): `static func pellet_directions(aim: Vector2, count: int, spread_deg: float, rng: RandomNumberGenerator) -> Array[Vector2]`; `static func try_fire(ammo: int) -> Dictionary` → `{fired:bool, ammo:int}`; `static func reload(ammo:int, reserve:int, capacity:int) -> Dictionary` → `{ammo:int, reserve:int}`. `EnemyAI` con `static func step(pos, target, speed, delta) -> Vector2` y estados `idle/chase/hurt`. `Enemy` con `hp`, `take_damage(n)`, parpadeo y retroceso al recibir daño. Escopeta: 6 perdigones, abanico de 30°, retroceso al jugador, apuntado asistido al enemigo más cercano en un cono de 60°.

- [ ] **Step 1: Escribir pruebas:** `test_pellet_count_and_within_spread`, `test_fire_with_zero_ammo_does_not_fire` (`fired == false`, `ammo == 0`), `test_fire_decrements_ammo`, `test_reload_limited_by_reserve`, `test_enemy_step_moves_toward_target`.
- [ ] **Step 2: Implementar las funciones y escenas.**
- [ ] **Step 3: Verificar en CI las pruebas; manual: disparar y matar un enemigo en el teléfono.**
- [ ] **Step 4: Commit** `feat: escopeta y enemigos`

### Task 9: Expedición, mochila y muerte

**Files:**
- Create: `scripts/run/expedition.gd`, `scripts/run/backpack.gd`, `scenes/field/field.tscn`, `scripts/field/field.gd`
- Modify: `scripts/core/game_state.gd`, `scripts/farm/farm.gd`
- Test: `tests/test_expedition.gd`

**Interfaces:**
- Consumes: `FieldGen.generate`, `GameState`.
- Produces: `Backpack` (`RefCounted`): `capacity:int = 12`, `items:Dictionary`, `func add(item:String, qty:int) -> int` (devuelve lo que NO cupo), `func clear()`, `func total() -> int`. `Expedition` (`RefCounted`): `start(seed_value:int)`, `current_field:int`, `static func next_biome(rng) -> String`, `func finish_survived(state) -> Dictionary` (mueve mochila al inventario de la granja y avanza 1 día) y `func finish_dead(state) -> Dictionary` (vacía mochila, avanza 1 día, no toca dinero ni parcelas salvo avanzar cultivos).

- [ ] **Step 1: Escribir pruebas:** `test_backpack_full_returns_overflow`, `test_survive_moves_items_to_farm`, `test_death_clears_backpack_keeps_money_and_plots`, `test_day_advances_on_both_endings`, `test_three_fields_per_expedition`, `test_resume_after_pause_does_not_duplicate_backpack` (guardar y cargar a mitad de expedición deja la misma mochila).
- [ ] **Step 2: Implementar las clases; guardar el estado de la expedición en `GameState` al cambiar de campo.**
- [ ] **Step 3: Escena de campo: carga el resultado de `FieldGen`, entrada izquierda, salida derecha; al cruzar la salida del tercer campo se vuelve a casa; al morir, pantalla "Te desmayaste…" con lo perdido.**
- [ ] **Step 4: Verificar en CI pruebas; manual: ciclo completo granja→3 campos→granja, y muerte.**
- [ ] **Step 5: Commit** `feat: expediciones, mochila y muerte`

### Task 10: Biomas y clima

**Files:**
- Create: `scripts/world/biome_theme.gd`, `shaders/weather_tint.gdshader`, `scenes/fx/weather.tscn`
- Modify: `data/biomes.json`, `scripts/field/field.gd`
- Test: `tests/test_biomes.gd`

**Interfaces:**
- Produces: `BiomeTheme.for_biome(id:String) -> Dictionary` con `{tint:Color, particle:String ("snow"|"rain"|"sand"|"spores"|"ash"|"none"), enemies:Array[String], resources:Array[String]}`; cada bioma define 3 enemigos y 2 recursos. `weather.tscn` con `GPUParticles2D` configurado según `particle` y el shader de tinte.

- [ ] **Step 1: Escribir pruebas:** `test_every_biome_has_enemies_and_resources`, `test_every_referenced_enemy_exists_in_data`, `test_unknown_biome_falls_back_to_meadow`.
- [ ] **Step 2: Implementar `BiomeTheme` y el clima por partículas y tinte.** Los shaders de xprite (`phase_surface`, `phase_water`) quedan como mejora posterior cuando existan los mapas generados.
- [ ] **Step 3: Verificar en CI pruebas; manual: ver cada bioma en el teléfono.**
- [ ] **Step 4: Commit** `feat: biomas y clima`

### Task 11: Pulido

**Files:**
- Create: `scripts/fx/screen_shake.gd`, `scripts/fx/hit_flash.gd`, `scripts/ui/title_screen.gd`, `scenes/ui/title_screen.tscn`
- Modify: `scripts/player/player.gd`, `scripts/combat/enemy.gd`
- Test: `tests/test_fx.gd`

**Interfaces:**
- Produces: `ScreenShake.offset(t: float, intensity: float, duration: float) -> Vector2` (decae a `Vector2.ZERO` cuando `t >= duration`). Pantalla de título "MicroFarmer" con Continuar/Nueva partida; sacudida al disparar, parpadeo blanco al golpear, bufanda que ondea.

- [ ] **Step 1: Escribir pruebas:** `test_shake_is_zero_after_duration`, `test_shake_magnitude_bounded_by_intensity`.
- [ ] **Step 2: Implementar los efectos y la pantalla de título.**
- [ ] **Step 3: Verificar en CI pruebas; manual: se siente bien el disparo y el golpe.**
- [ ] **Step 4: Commit** `feat: pulido y pantalla de título`
