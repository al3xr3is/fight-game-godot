class_name ProjectileManager
extends Node

## Sistema responsável por atualizar a física dos projéteis deterministicamente.

static func update(state: GameState) -> void:
    for proj in state.projectiles:
        if not proj.active:
            continue
            
        # Movimenta o projétil
        proj.x = FixedMath.add(proj.x, proj.velocity_x)
        proj.y = FixedMath.add(proj.y, proj.velocity_y)
        proj.total_frames += 1
        
        # Destruir projétil se sair da tela lógica (com folga)
        # Assumindo cenário lógico de 0 a 1280. Damos 500 para cada lado.
        var limit_left = FixedMath.to_fixed(-500.0)
        var limit_right = FixedMath.to_fixed(1780.0)
        
        if proj.x < limit_left or proj.x > limit_right:
            proj.active = false
