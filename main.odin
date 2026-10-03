package main

import rl "vendor:raylib"
import la "core:math/linalg"

main :: proc() {
    rl.InitWindow(1280, 720, "Asterodins")
    defer rl.CloseWindow()

    player_color : rl.Color = {10, 10, 245, 255}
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

        rl.DrawCircleV(player_pos, 30, player_color) // draw player

        rl.EndDrawing()
    }

}
