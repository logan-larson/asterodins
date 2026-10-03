package main

import rl "vendor:raylib"
import la "core:math/linalg"

Vec2 :: [2]f32

draw_player_x_y :: proc(x, y: f32) {
    pos : Vec2 = {x, y}

    draw_player_vec2(pos)    
}

draw_player_vec2 :: proc(pos: Vec2) {
    player_color : rl.Color = {10, 10, 245, 255}

    p1 : Vec2 = {pos.x, (pos.y - 20)}
    p2 : Vec2 = {(pos.x - 10), (pos.y + 10)}
    p3 : Vec2 = {(pos.x + 10), (pos.y + 10)}

    rl.DrawTriangle(p1, p2, p3, player_color)
}

draw_player :: proc{draw_player_x_y, draw_player_vec2}

main :: proc() {
    rl.InitWindow(1280, 720, "Asterodins")
    defer rl.CloseWindow()

    player_pos: [2]f32 = {640, 320}
    player_speed: f32 = 10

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
        player_pos += la.normalize0(input) * player_speed * rl.GetFrameTime()

        // Render
        rl.BeginDrawing()
        rl.ClearBackground({15, 15, 30, 255})

        draw_player(player_pos)

        rl.EndDrawing()
    }

}
