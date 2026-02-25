class_name FixedMath
# Pura utilidade estática, não precisa herdar de Node.

## Implementação de matemática de ponto fixo (Fixed-Point Arithmetic).
## Essencial para garantir simulações determinísticas.

const SCALE = 1000

## Converte um número float para sua representação em ponto fixo.
static func to_fixed(n: float) -> int:
	return int(round(n * SCALE))

## Converte um número de ponto fixo de volta para float (para renderização).
static func to_float(n: int) -> float:
	return float(n) / SCALE

## Soma dois números em ponto fixo.
static func add(a: int, b: int) -> int:
	return a + b

## Subtrai dois números em ponto fixo.
static func sub(a: int, b: int) -> int:
	return a - b

## Multiplica dois números em ponto fixo mantendo a escala.
static func mul(a: int, b: int) -> int:
	return (a * b) / SCALE
