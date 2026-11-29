extends RefCounted
## Base de las pruebas: acumula fallos que el runner imprime.

var failures: Array[String] = []

func assert_eq(actual: Variant, expected: Variant, msg: String = "") -> void:
	if typeof(actual) != typeof(expected) or actual != expected:
		failures.append("%s: esperado %s, obtenido %s" % [msg, str(expected), str(actual)])

func assert_true(cond: bool, msg: String = "") -> void:
	if not cond:
		failures.append("%s: se esperaba true" % msg)
