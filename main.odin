package main

import rl "vendor:raylib"
import la "core:math/linalg"
import "core:math/rand"

SCREEN_WIDTH :: 1280
SCREEN_HEIGHT :: 720

Vec2 :: [2]f32

Bullet :: struct {
    pos: Vec2,
    vel: Vec2,
    dir: f32,
    active: bool,
}

Asteroid :: struct {
    pos: Vec2,
    vel: Vec2,
    dir: f32,
    active: bool,
    size: f32,
}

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

draw_bullet_raw :: proc(pos: Vec2, vel: Vec2, dir: f32) {
    bullet_color : rl.Color = {255, 255, 255, 255}
    bullet_length : f32 = 25

    p2 : Vec2 = pos + la.normalize(vel) * bullet_length

    rl.DrawLineEx(pos, p2, 5, bullet_color)
}

draw_bullet_struct :: proc(bullet: Bullet) {
    draw_bullet_raw(bullet.pos, bullet.vel, bullet.dir)
}

draw_bullet :: proc {
    draw_bullet_raw,
    draw_bullet_struct,
}

draw_asteroid_raw :: proc(pos: Vec2, vel: Vec2, dir: f32, size: f32) {
    asteroid_color : rl.Color = {255, 255, 255, 255}

    rl.DrawCircleV(pos, size, asteroid_color)
}

draw_asteroid_struct :: proc(asteroid: Asteroid) {
    draw_asteroid_raw(asteroid.pos, asteroid.vel, asteroid.dir, asteroid.size)
}

draw_asteroid :: proc {
    draw_asteroid_raw,
    draw_asteroid_struct,
}

calculate_screen_wrap :: proc(pos: Vec2, screen_width, screen_height: f32) -> Vec2 {
    wrapped_pos := pos

    if pos.x < 0 {
        wrapped_pos.x = screen_width
        wrapped_pos.y = screen_height - pos.y
    } else if pos.x > screen_width {
        wrapped_pos.x = 0
        wrapped_pos.y = screen_height - pos.y
    }

    if pos.y < 0 {
        wrapped_pos.y = screen_height
        wrapped_pos.x = screen_width - pos.x
    } else if pos.y > screen_height {
        wrapped_pos.y = 0
        wrapped_pos.x = screen_width - pos.x
    }

    return wrapped_pos
}

within_screen_bounds :: proc(pos: Vec2, edge_buffer: f32 = 0) -> bool {
    if pos.x < 0 - edge_buffer {
        return false
    } else if pos.x > SCREEN_WIDTH + edge_buffer {
        return false
    }

    if pos.y < 0 - edge_buffer {
        return false
    } else if pos.y > SCREEN_HEIGHT + edge_buffer {
        return false
    }
    return true
}
 
main :: proc() {

    rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Asterodins")
    defer rl.CloseWindow()

    rl.SetTargetFPS(60)

    player_pos: [2]f32 = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2}
    player_dir_deg: f32 = 0
    player_dir: f32 = 0
    player_vel: Vec2 = {0, 0}
    player_force_dir: Vec2 = {0, 0}

    player_speed: f32 = 7
    player_accel: f32 = 10
    player_fric: f32 = 5
    player_rot_speed: f32 = 100
    player_max_vel: f32 = 5

    bullets: [100]Bullet
    bullet_vel : f32 = 20

    asteroids: [100]Asteroid
    asteroid_min_vel: f32 = 1
    asteroid_max_vel: f32 = 4
    for &a in asteroids {
        // Get initial random position withing screen
        // TODO: add buffer around player
        // so asteroids don't spawn inside player
        a.pos = {rand.float32_range(0, SCREEN_WIDTH), rand.float32_range(0, SCREEN_HEIGHT)}

        a.size = rand.float32_range(25, 100)
        t: f32 = (125 - a.size) / 25
            
        x_vel := rand.float32_range(-2, 2)
        y_vel := rand.float32_range(-2, 2)
        vel_dir : Vec2 = {x_vel, y_vel}
        a.vel = la.normalize(vel_dir) * t
    }


    for !rl.WindowShouldClose() {
        // Gather Input 
        // TODO: move input into a struct
        input: [2]f32
        shooting: bool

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

        // shooting input
        shooting = rl.IsKeyPressed(.SPACE)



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

        // Screen wrap player when out of bounds
        wrapped_player_pos := calculate_screen_wrap(player_pos, SCREEN_WIDTH, SCREEN_HEIGHT)
        player_pos = wrapped_player_pos

        // Shooting
        has_shot := false

        // Update bullet positions and determine if active
        for &b in bullets {
            b.pos += b.vel

            if b.active && !within_screen_bounds(b.pos, 30) {
                b.active = false
            }

            if shooting && !has_shot && !b.active {
                b.active = true
                b.pos = player_pos

                b.vel.x = la.cos(player_dir) * bullet_vel
                b.vel.y = la.sin(player_dir) * bullet_vel

                has_shot = true
            }
        }

        for &a in asteroids {
            a.pos += a.vel

            wrapped_pos := calculate_screen_wrap(a.pos, SCREEN_WIDTH, SCREEN_HEIGHT)
            a.pos = wrapped_pos
        }



        // Render
        rl.BeginDrawing()
        rl.ClearBackground({15, 15, 30, 255})

        rl.DrawGrid(20, 100)

        draw_player(player_pos, player_dir)

        for &b in bullets {
            draw_bullet(b)
        }

        for &a in asteroids {
            draw_asteroid(a)
        }

        // TODO: draw components of velocity vector
        debug_velocity: DebugStatement = {
            label = "Velocity: ",
            value = f32(la.length(player_vel)),
        }

        debug_shooting: DebugStatement = {
            label = "Shooting: ",
            value = bool(shooting),
        }

        num_active_bullets := 0
        for &b in bullets {
            if b.active {
                num_active_bullets += 1
            }
        }
        debug_bullets: DebugStatement = {
            label = "Active Bullets: ",
            value = i32(num_active_bullets),
        }

        draw_debug(debug_velocity, debug_shooting, debug_bullets)
        
        rl.EndDrawing()
    }

}
