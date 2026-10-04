package main

import rl "vendor:raylib"
import la "core:math/linalg"

Vec2 :: [2]f32

apply_rotation :: proc(origin, pos: Vec2, dir: f32) -> Vec2 {
    // x_rot : f32 = (pos.x * la.cos(dir)) - (pos.y * la.sin(dir))
    // y_rot : f32 = (pos.x * la.sin(dir)) + (pos.y * la.cos(dir))
    x_rot : f32 = (origin.x + ((pos.x - origin.x) * la.cos(dir))) - ((pos.y - origin.y) * la.sin(dir))
    y_rot : f32 = (origin.y + ((pos.x - origin.x) * la.sin(dir))) + ((pos.y - origin.y) * la.cos(dir))

    return [2]f32{x_rot, y_rot}
}

draw_player :: proc(pos: Vec2, dir: f32) {
    player_color : rl.Color = {10, 10, 245, 255}

    p1 : Vec2 = {pos.x, (pos.y - 20)}
    p2 : Vec2 = {(pos.x - 10), (pos.y + 10)}
    p3 : Vec2 = {(pos.x + 10), (pos.y + 10)}

    p1_rot : Vec2 = apply_rotation(pos, p1, dir)
    p2_rot : Vec2 = apply_rotation(pos, p2, dir)
    p3_rot : Vec2 = apply_rotation(pos, p3, dir)

    rl.DrawTriangle(p1_rot, p2_rot, p3_rot, player_color)
}


main :: proc() {
    rl.InitWindow(1280, 720, "Asterodins")
    defer rl.CloseWindow()

    player_pos: [2]f32 = {640, 320}
    player_dir: f32 = 0

    player_speed: f32 = 10
    player_rot_speed: f32 = 10

    for !rl.WindowShouldClose() {
        // Gather Input 
        input: [2]f32

        if rl.IsKeyDown(.UP) {
            input.y -= 1
        }
        if rl.IsKeyDown(.DOWN) {
            input.y += 1
        }
        if rl.IsKeyDown(.LEFT) {
            input.x -= 1
        }
        if rl.IsKeyDown(.RIGHT) {
            input.x += 1
        }

        // Update State
        player_dir += input.x * player_rot_speed * rl.GetFrameTime()
        player_pos += la.normalize0(input) * player_speed * rl.GetFrameTime()

        // Render
        rl.BeginDrawing()
        rl.ClearBackground({15, 15, 30, 255})

        draw_player(player_pos, player_dir)

        rl.EndDrawing()
    }

}
