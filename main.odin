package main

import rl "vendor:raylib"
import la "core:math/linalg"
import "core:math"

Vec2 :: [2]f32

apply_rotation :: proc(origin, pos: Vec2, dir: f32) -> Vec2 {
    x_rot : f32 = (origin.x + ((pos.x - origin.x) * la.cos(dir))) - ((pos.y - origin.y) * la.sin(dir))
    y_rot : f32 = (origin.y + ((pos.x - origin.x) * la.sin(dir))) + ((pos.y - origin.y) * la.cos(dir))

    return [2]f32{x_rot, y_rot}
}

draw_player :: proc(pos: Vec2, dir: f32) {
    player_color : rl.Color = {10, 10, 245, 255}

    p1 : Vec2 = {(pos.x + 40), pos.y}
    p2 : Vec2 = {(pos.x - 20), (pos.y - 20)}
    p3 : Vec2 = {(pos.x - 20), (pos.y + 20)}

    p1_rot : Vec2 = apply_rotation(pos, p1, dir)
    p2_rot : Vec2 = apply_rotation(pos, p2, dir)
    p3_rot : Vec2 = apply_rotation(pos, p3, dir)

    rl.DrawTriangle(p1_rot, p2_rot, p3_rot, player_color)
}

main :: proc() {
    rl.InitWindow(1280, 720, "Asterodins")
    defer rl.CloseWindow()

    rl.SetTargetFPS(60)

    player_pos: [2]f32 = {640, 320}
    player_dir_deg: f32 = 0
    player_dir: f32 = 0
    player_vel: Vec2 = {0, 0}
    player_force_dir: Vec2 = {0, 0}

    player_speed: f32 = 7
    player_accel: f32 = 10
    player_fric: f32 = 5
    player_rot_speed: f32 = 100
    player_max_vel: f32 = 5


    for !rl.WindowShouldClose() {
        // Gather Input 
        input: [2]f32

        if rl.IsKeyDown(.UP) {
            input.y += 1
        }
        if rl.IsKeyDown(.DOWN) {
            input.y -= 1
        }
        if rl.IsKeyDown(.LEFT) {
            input.x -= 1
        }
        if rl.IsKeyDown(.RIGHT) {
            input.x += 1
        }

        // Update State - Simulate
        player_dir_offset := input.x * player_rot_speed * rl.GetFrameTime() // Calc the amount in degrees the player should rotate
        player_dir_deg += player_dir_offset // apply offset to accumulated player rotation
        player_dir = la.to_radians(player_dir_deg)

        player_force_dir.x = input.y * la.cos(player_dir)
        player_force_dir.y = input.y * la.sin(player_dir)

        player_vel += player_force_dir * player_speed * rl.GetFrameTime()

        // Cap player velocity
        player_vel_mag := la.length(player_vel)
        if player_vel_mag > player_max_vel {
            // normalize the player velocity and multiply by max to clamp
            player_vel = la.normalize(player_vel) * player_max_vel
        }

        // Apply friction when no input is held

        player_pos += player_vel

        // Render
        rl.BeginDrawing()
        rl.ClearBackground({15, 15, 30, 255})

        rl.DrawGrid(20, 100)

        draw_player(player_pos, player_dir)

        // TODO: draw components of velocity vector
        debug_velocity: DebugValue = {
            float_value = la.length(player_vel),
            type = DebugType.FLOAT,
            label = "Velocity: ",
        }

        draw_debug(debug_velocity)
        
        rl.EndDrawing()
    }

}
