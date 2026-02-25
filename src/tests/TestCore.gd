extends SceneTree

func _init():
	print("--- Iniciando Verificação do Core ---")
	
	# Teste FixedMath
	var val = FixedMath.to_fixed(10.5)
	assert(val == 10500)
	print("FixedMath: OK")
	
	# Teste GameState e PlayerState
	var state = GameState.new()
	assert(state.players.size() == 2)
	assert(state.players[0] is PlayerState)
	print("GameState & PlayerState: OK")
	
	# Teste GameSimulator
	var simulator = GameSimulator.new()
	var initial_frame = state.frame
	simulator.simulate(state, [null, null])
	assert(state.frame == initial_frame + 1)
	print("GameSimulator: OK")
	
	# Teste Box Update
	var p = state.players[0]
	p.x = 100
	p.y = 200
	simulator._update_boxes(p)
	assert(p.hurtbox.position.x == 100)
	assert(p.hurtbox.size.y == FixedMath.to_fixed(100.0))
	print("Hitbox Logic: OK")
	
	print("--- Verificação Concluída com Sucesso ---")
	quit()
