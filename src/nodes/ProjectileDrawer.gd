extends Node2D

var game_state: GameState

func _draw():
	if not game_state: return
	
	for proj in game_state.projectiles:
		if proj.active:
			var px = FixedMath.to_float(proj.x)
			var py = FixedMath.to_float(proj.y)
			
			var w = float(proj.active_hitbox.size.x) / 65536.0
			var h = float(proj.active_hitbox.size.y) / 65536.0
			var ox = float(proj.active_hitbox.position.x) / 65536.0
			var oy = float(proj.active_hitbox.position.y) / 65536.0
			
			var rect = Rect2(px + ox, py + oy, w, h)
			
			var color = Color(0.0, 0.8, 1.0, 0.8) # Hadouken Azul
			if "STRONG" in proj.name:
				color = Color(1.0, 0.2, 0.2, 0.8) # Hadouken Vermelho
			elif "MEDIUM" in proj.name:
				color = Color(1.0, 1.0, 0.2, 0.8) # Hadouken Amarelo
			
			draw_circle(Vector2(px, py), 20.0, color)
			# Também desenha a hitbox para debug
			draw_rect(rect, Color.WHITE, false, 2.0)
