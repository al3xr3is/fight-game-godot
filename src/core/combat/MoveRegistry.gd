class_name MoveRegistry
# Registro estático de movimentos.

## Registro de todos os movimentos disponíveis no jogo.

static func get_moves() -> Array[MoveDefinition]:
	var moves: Array[MoveDefinition] = BaseMovelist.get_base_moves()
	
	# Personagens específicos adicionarão seus golpes especiais aqui por cima da lista base
	
	return moves
