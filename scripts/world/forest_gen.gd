extends RefCounted
## Generador del bosque (el unico bioma por ahora). Determinista: la misma semilla da el mismo bosque.
## Bosque: {seed, size, cells[y][x] (0 libre, 1 arbol o roca), entrance, exit,
##         enemies [{type, pos}], nodes [{item, pos}], grass [pos]}

const ENEMIES := ["slime", "wolf", "mushroom"]
const RESOURCES := ["wood", "herb", "stone"]

const DEFAULT_SIZE := Vector2i(40, 22)
const OBSTACLE_DENSITY := 0.13
const ENEMY_MIN_X := 8

static func generate(seed_value: int, size: Vector2i = DEFAULT_SIZE) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var w := size.x
	var h := size.y

	var cells: Array = []
	for y in h:
		var row: Array = []
		for x in w:
			var wall := y == 0 or y == h - 1
			var rock := x >= 3 and x <= w - 4 and rng.randf() < OBSTACLE_DENSITY
			row.append(1 if (wall or rock) else 0)
		cells.append(row)

	# Camino garantizado de 2 casillas de ancho que se desvia hacia arriba o abajo.
	var cur := rng.randi_range(3, h - 4)
	var entrance := Vector2i(0, cur)
	for x in w:
		cells[cur][x] = 0
		cells[cur + 1][x] = 0
		if rng.randf() < 0.35:
			cur = clampi(cur + (1 if rng.randf() < 0.5 else -1), 2, h - 3)
			cells[cur][x] = 0
			cells[cur + 1][x] = 0
	var exit_cell := Vector2i(w - 1, cur)

	# Posiciones libres, mezcladas con la misma semilla.
	var free: Array[Vector2i] = []
	for y in range(1, h - 1):
		for x in range(3, w - 3):
			if cells[y][x] == 0:
				free.append(Vector2i(x, y))
	_shuffle(free, rng)

	var enemies: Array = []
	var nodes: Array = []
	var enemy_target := rng.randi_range(8, 13)
	var node_target := rng.randi_range(4, 7)
	var used := {}
	for p in free:
		if enemies.size() >= enemy_target:
			break
		if p.x >= ENEMY_MIN_X:
			used[p] = true
			enemies.append({"type": ENEMIES[rng.randi() % ENEMIES.size()], "pos": p})
	for p in free:
		if nodes.size() >= node_target:
			break
		if not used.has(p):
			used[p] = true
			nodes.append({"item": RESOURCES[rng.randi() % RESOURCES.size()], "pos": p})

	# Cesped: solo adorno, en casillas libres que no usan ni enemigos ni recursos.
	var grass: Array = []
	for p in free:
		if not used.has(p) and rng.randf() < 0.45:
			grass.append(p)

	return {"seed": seed_value, "size": size, "cells": cells, "entrance": entrance,
		"exit": exit_cell, "enemies": enemies, "nodes": nodes, "grass": grass}

static func _shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp

## Busqueda en anchura de la entrada a la salida (4 vecinos).
static func is_reachable(field: Dictionary) -> bool:
	var cells: Array = field["cells"]
	var goal: Vector2i = field["exit"]
	var start: Vector2i = field["entrance"]
	var size: Vector2i = field["size"]
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var p := queue[head]
		head += 1
		if p == goal:
			return true
		for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = p + d
			if q.x < 0 or q.y < 0 or q.x >= size.x or q.y >= size.y:
				continue
			if cells[q.y][q.x] != 0 or seen.has(q):
				continue
			seen[q] = true
			queue.append(q)
	return false
