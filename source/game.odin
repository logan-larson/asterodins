package game

import "core:math"
import rl "vendor:raylib"
import la "core:math/linalg"
import "core:math/rand"
import "core:fmt"
import "core:c"

// --- TYPE DEF --- 
Vec2 :: [2]f32
Line :: [2]Vec2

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
    ang_vel: f32,
    active: bool,
    size: f32,
    seed: u64,
    time_to_live: f32,
}

GameState :: enum {
    StartScreen,
    InGame,
    GameOver,
}

// TODO: expand with a union of origin and anchor
Anchor :: enum {
    TopLeft,
    TopCenter,
    TopRight,
    MiddleLeft,
    MiddleCenter,
    MiddleRight,
    BottomLeft,
    BottomCenter,
    BottomRight,
}

// --- TOP LEVEL CONSTANTS --- 
GAME_WIDTH :: 1920
GAME_HEIGHT :: 1080

INIT_WINDOW_WIDTH :: 1280
INIT_WINDOW_HEIGHT :: 720

BG_COLOR : rl.Color : {37, 64, 159, 255}

GRID_OFFSET :: 100

PLAYER_SPEED: f32 = 7
PLAYER_ROT_SPEED: f32 = 150
PLAYER_MAX_VEL: f32 = 5
PLAYER_MAX_THRUSTER: f32 = 60

MAX_THRUSTER_CHUNKS :: 8
DEFAULT_THRUSTER_CHUNK_SPAWN_TIME :: 0.1

BULLET_VEL : f32 = 20
BULLET_LENGTH : f32 : 25

ASTEROID_MAX_ANG_VEL: f32 : 2
ASTEROID_CHUNK_TIME_TO_LIVE : f32 : 0.5

CAMERA_FOLLOW_SPEED: f32 = 5.0

// --- TOP LEVEL VARIABLES ---

run: bool
debug_mode := ODIN_DEBUG

main_font : rl.Font

shoot_sound: rl.Sound
explosion_sound: rl.Sound
thruster_sound: rl.Sound
die_sound: rl.Sound

music: rl.Music

master_volume: f32 = 0.5

target: rl.RenderTexture2D

camera: rl.Camera2D
infinite_mode: bool

player_pos : [2]f32 = {GAME_WIDTH / 2, GAME_HEIGHT / 2}
player_dir : f32 = 0
player_vel : Vec2 = {0, 0}

player_thruster: f32 = 0

thruster_chunks: [50]Asteroid
thruster_chunk_spawn_time: f32 = DEFAULT_THRUSTER_CHUNK_SPAWN_TIME
num_thruster_chunks_active: i32

bullets: [100]Bullet

asteroids: [100]Asteroid

asteroid_chunks: [100]Asteroid

max_asteroids := 1
num_asteroids_spawned := 0

current_state : GameState = .StartScreen

score : int = 0


// --- RENDERING PROCS ---

draw_grid :: proc(offset: i32 = GRID_OFFSET) {
    num_lines_width := GAME_WIDTH / offset
    num_lines_height := GAME_HEIGHT / offset

    init_width_offset := (GAME_WIDTH % offset) / 2
    init_height_offset := (GAME_HEIGHT % offset) / 2
    
    lines_width := make([dynamic]Line, 0, num_lines_width + 1)
    defer delete(lines_width)
    lines_height := make([dynamic]Line, 0, num_lines_height + 1)
    defer delete(lines_height)

    for i := i32(0); i < i32(cap(lines_width)); i += 1 {
        p1: Vec2 = {f32(init_width_offset) + f32(offset * i), 0}
        p2: Vec2 = {f32(init_width_offset) + f32(offset * i), f32(GAME_HEIGHT)}
        l: Line = {p1, p2}
        append(&lines_width, l)
    }

    for i := i32(0); i < i32(cap(lines_height)); i += 1 {
        p1: Vec2 = {0, f32(init_height_offset) + f32(offset * i)}
        p2: Vec2 = {f32(GAME_WIDTH),f32(init_height_offset) + f32(offset * i)}
        l: Line = {p1, p2}
        append(&lines_height, l)
    }

    draw_lines(..lines_width[:], thickness = 1, color = {255, 255, 255, 100})
    draw_lines(..lines_height[:], thickness = 1, color = {255, 255, 255, 100})
}

draw_player :: proc(pos: Vec2, dir: f32, thruster: f32) {
    player_color : rl.Color = {255, 255, 255, 255}

    p1 : Vec2 = {(pos.x + 40), pos.y}
    p2 : Vec2 = {(pos.x - 20), (pos.y - 25)}
    p3 : Vec2 = {(pos.x - 20), (pos.y + 25)}
    p4 : Vec2 = {(pos.x - 5), pos.y}

    p1_rot : Vec2 = apply_rotation(pos, p1, dir)
    p2_rot : Vec2 = apply_rotation(pos, p2, dir)
    p3_rot : Vec2 = apply_rotation(pos, p3, dir)
    p4_rot : Vec2 = apply_rotation(pos, p4, dir)

    l1: Line = {p1_rot, p2_rot}
    l2: Line = {p2_rot, p4_rot}
    l3: Line = {p4_rot, p3_rot}
    l4: Line = {p3_rot, p1_rot}

    draw_lines(l1, l2, l3, l4, color = player_color)
    rl.DrawCircleV(p1_rot, 2.5, player_color)
    rl.DrawCircleV(p2_rot, 2.5, player_color)
    rl.DrawCircleV(p3_rot, 2.5, player_color)
    rl.DrawCircleV(p4_rot, 2.5, player_color)
}

draw_lines :: proc(lines: ..Line, thickness: f32 = 5, color: rl.Color = {255, 255, 255, 255}) {
    for l in lines {
        rl.DrawLineEx(l.x, l.y, thickness, color)
    }
}

draw_bullet_raw :: proc(pos: Vec2, vel: Vec2, dir: f32) {
    bullet_color : rl.Color = {255, 255, 255, 255}

    p2 : Vec2 = pos + la.normalize(vel) * BULLET_LENGTH

    rl.DrawLineEx(pos, p2, 5, bullet_color)
}

draw_bullet_struct :: proc(bullet: Bullet) {
    draw_bullet_raw(bullet.pos, bullet.vel, bullet.dir)
}

draw_bullet :: proc {
    draw_bullet_raw,
    draw_bullet_struct,
}

get_asteroid_points :: proc(a: Asteroid) -> (points: [8]Vec2) {
    // create seeded generator
    def_rand_state := rand.create_u64(a.seed)
    rand_gen := rand.default_random_generator(&def_rand_state)

    for &p, i in points {
        deg_offset := f32(i * 45)
        rad_offset := la.to_radians(a.dir + deg_offset)

        x_mult := la.cos(rad_offset)
        y_mult := la.sin(rad_offset)

        circ_offset := rand.float32_range(-20, 20, rand_gen)

        x := x_mult * (a.size + circ_offset)
        y := y_mult * (a.size + circ_offset)
         
        p = {a.pos.x + x, a.pos.y + y}
    }
    return
}

draw_asteroid :: proc(a: Asteroid) {
    points: [8]Vec2 = get_asteroid_points(a)
    lines: [8]Line

    for &p, i in points {
        // draw rounded corner
        rl.DrawCircleV(p, 2.5, rl.WHITE)

        // create lines from points
        if i > 0 {
            lines[i] = {points[i-1], p}
        }
    }

    lines[0] = {points[0], points[len(points)-1]}

    // draw lines
    draw_lines(..lines[:])
}

draw_asteroid_chunk :: proc(pos: Vec2, vel: Vec2, dir: f32, size: f32, seed: u64, time_to_live: f32 = -99) {
    // create seeded generator
    def_rand_state := rand.create_u64(seed)
    rand_gen := rand.default_random_generator(&def_rand_state)

    // set points around circle offset by random number
    points: [4]Vec2
    lines: [4]Line

    new_size := size * time_to_live

    for &p, i in points {
        deg_offset := f32(i * 90)
        rad_offset := la.to_radians(dir + deg_offset)

        x_mult := la.cos(rad_offset)
        y_mult := la.sin(rad_offset)

        circ_offset := rand.float32_range(-1, 1, rand_gen)

        x := x_mult * (new_size + circ_offset)
        y := y_mult * (new_size + circ_offset)
         
        p = {pos.x + x, pos.y + y}

        // draw rounded corner
        rl.DrawCircleV(p, 2.5, rl.WHITE)

        // create lines from points
        if i > 0 {
            lines[i] = {points[i-1], p}
        }
    }

    lines[0] = {points[0], points[len(points)-1]}

    // draw lines
    draw_lines(..lines[:])
}

draw_text :: proc(text: cstring, position: Vec2, font: Maybe(rl.Font) = nil, size: f32 = 16, anchor: Anchor = .TopLeft, color: rl.Color = rl.BLACK, spacing: f32 = 0) {
    // Get default font
    font_val, font_val_ok := font.(rl.Font)
    if !font_val_ok {
        font_val = rl.GetFontDefault()
    }

    // Measure text
    text_dim := rl.MeasureTextEx(font_val, text, size, spacing)

    // Set origin based on anchor and measurements
    pos: Vec2 = position
    switch anchor {
    case .TopLeft:
        pos = position
    case .TopCenter:
        pos.x -= text_dim.x / 2
    case .TopRight:
        pos.x -= text_dim.x
    case .MiddleLeft:
        pos.x = position.x
        pos.y -= text_dim.y / 2
    case .MiddleCenter:
        pos.x -= text_dim.x / 2
        pos.y -= text_dim.y / 2
    case .MiddleRight:
        pos.x -= text_dim.x
        pos.y -= text_dim.y / 2
    case .BottomLeft:
        pos.x = position.x
        pos.y -= text_dim.y
    case .BottomCenter:
        pos.x -= text_dim.x / 2
        pos.y -= text_dim.y
    case .BottomRight:
        pos.x -= text_dim.x
        pos.y -= text_dim.y
    }

    // Draw text
    rl.DrawTextEx(font_val, text, pos, size, spacing, color)

    if debug_mode {
        rl.DrawCircleV(position, 10, rl.RED)
    }
}

// --- SIMULATION PROCS ---

apply_rotation :: proc(origin, pos: Vec2, dir: f32) -> Vec2 {
    x_rot : f32 = (origin.x + ((pos.x - origin.x) * la.cos(dir))) - ((pos.y - origin.y) * la.sin(dir))
    y_rot : f32 = (origin.y + ((pos.x - origin.x) * la.sin(dir))) + ((pos.y - origin.y) * la.cos(dir))

    return [2]f32{x_rot, y_rot}
}

calculate_screen_wrap :: proc(pos: Vec2, edge_buffer: f32 = 0) -> Vec2 {
    wrapped_pos := pos

    if pos.x < 0 - edge_buffer {
        wrapped_pos.x = GAME_WIDTH + edge_buffer
    } else if pos.x > GAME_WIDTH + edge_buffer {
        wrapped_pos.x = 0 - edge_buffer
    }

    if pos.y < 0 - edge_buffer {
        wrapped_pos.y = GAME_HEIGHT + edge_buffer
    } else if pos.y > GAME_HEIGHT + edge_buffer {
        wrapped_pos.y = 0 - edge_buffer
    }

    return wrapped_pos
}

within_screen_bounds :: proc(pos: Vec2, edge_buffer: f32 = 0) -> bool {
    if pos.x < 0 - edge_buffer {
        return false
    } else if pos.x > GAME_WIDTH + edge_buffer {
        return false
    }

    if pos.y < 0 - edge_buffer {
        return false
    } else if pos.y > GAME_HEIGHT + edge_buffer {
        return false
    }
    return true
}

spawn_asteroid :: proc(a: ^Asteroid, seed: u64, size: f32 = 0, split_pos: Vec2 = {0,0}) {
    if a.active == true {
        return
    }

    if size == 0 {
        a.size = rand.float32_range(85, 100)
    } else {
        // Split asteroid spawning
        // IMPORTANT: Assumes position is passed in!!
        a.size = size
        x_vel := rand.float32_range(-2, 2)
        y_vel := rand.float32_range(-2, 2)
        a.pos = split_pos
        t: f32 = (125 - a.size) / 25
            
        vel_dir : Vec2 = {x_vel, y_vel}
        a.vel = la.normalize(vel_dir) * t

        a.ang_vel = rand.float32_range(-ASTEROID_MAX_ANG_VEL, ASTEROID_MAX_ANG_VEL)

        a.seed = seed

        a.active = true
        return
    }

    side := rand.int32_range(0, 4)
    x_vel := rand.float32_range(-2, 2)
    y_vel := rand.float32_range(-2, 2)

    // TODO: while loop for valid position
    a.pos = player_pos
    for la.distance(player_pos, a.pos) < 150 {
        switch side {
        case 0: // Top
            a.pos = {rand.float32_range(0, GAME_WIDTH), 0 - a.size}
            y_vel = rand.float32_range(1, 2)
        case 1: // Right
            a.pos = {GAME_WIDTH + a.size, rand.float32_range(0, GAME_HEIGHT)}
            x_vel = rand.float32_range(-2, -1)
        case 2: // Left
            a.pos = {0 - a.size, rand.float32_range(0, GAME_HEIGHT)}
            x_vel = rand.float32_range(1, 2)
        case 3: // Bottom
            a.pos = {rand.float32_range(0, GAME_WIDTH), GAME_HEIGHT + a.size}
            y_vel = rand.float32_range(-2, -1)
        }
    }

    t: f32 = (125 - a.size) / 25
        
    vel_dir : Vec2 = {x_vel, y_vel}
    a.vel = la.normalize(vel_dir) * t

    a.seed = seed

    // TODO: determine if ang vel should scale with size
    a.ang_vel = rand.float32_range(-ASTEROID_MAX_ANG_VEL, ASTEROID_MAX_ANG_VEL)

    a.active = true
}

spawn_asteroid_chunk :: proc(a: ^Asteroid, seed: u64, size: f32 = 0, split_pos: Vec2 = {0,0}) {
    if a.active == true {
        return
    }

    // Split asteroid spawning
    // IMPORTANT: Assumes position is passed in!!
    a.size = size
    x_vel := rand.float32_range(-2, 2)
    y_vel := rand.float32_range(-2, 2)
    a.pos = split_pos
    t: f32 = (125 - a.size) / 25
        
    vel_dir : Vec2 = {x_vel, y_vel}
    a.vel = la.normalize(vel_dir) * t

    a.ang_vel = rand.float32_range(-ASTEROID_MAX_ANG_VEL * 3, ASTEROID_MAX_ANG_VEL * 3)

    a.seed = seed
    a.time_to_live = ASTEROID_CHUNK_TIME_TO_LIVE

    a.active = true
}

spawn_thruster_chunk :: proc(a: ^Asteroid, seed: u64, size: f32 = 0, pos: Vec2 = {0,0}, dir: f32) {
    if a.active == true {
        return
    }

    // Split asteroid spawning
    // IMPORTANT: Assumes position is passed in!!
    a.size = size
    x_vel := rand.float32_range(-0.5, 0.5)
    y_vel := rand.float32_range(0, 4)
        
    dir_rad := la.to_radians(dir + 90)

    vel_dir : Vec2
    vel_dir.x = x_vel * la.cos(dir_rad) - y_vel * la.sin(dir_rad)
    vel_dir.y = x_vel * la.sin(dir_rad) + y_vel * la.cos(dir_rad)

    a.pos = pos + la.normalize(vel_dir) * 25

    a.vel = la.normalize(vel_dir) * PLAYER_SPEED

    a.ang_vel = rand.float32_range(-ASTEROID_MAX_ANG_VEL * 3, ASTEROID_MAX_ANG_VEL * 3)

    a.seed = seed
    a.time_to_live = ASTEROID_CHUNK_TIME_TO_LIVE

    a.active = true
}

reset :: proc() {
    // What else needs to be reset??
    player_pos = {GAME_WIDTH / 2, GAME_HEIGHT / 2}
    player_dir = 0
    player_vel = {0, 0}

    max_asteroids = 1
    num_asteroids_spawned = 0
    for &a, i in asteroids {
        // Get initial random position withing screen
        // TODO: add buffer around player
        // so asteroids don't spawn inside player
        a.active = false

        if num_asteroids_spawned < max_asteroids && a.active == false {
            num_asteroids_spawned += 1
            spawn_asteroid(&a, u64(i))
        }
    }

    for &a in asteroid_chunks {
        a.active = false
    }

    for &b in bullets {
        b.active = false
    }

    for &t in thruster_chunks {
        t.active = false
    }

    if current_state != .InGame {
        score = 0
    }

    rl.BeginTextureMode(target)
    draw_grid()
    rl.EndTextureMode()

    draw_target()

    rl.StopSound(thruster_sound)
}

draw_target :: proc() {
    rl.BeginDrawing()

    rl.ClearBackground(BG_COLOR)

    scale := math.min(f32(rl.GetScreenWidth())/GAME_WIDTH, f32(rl.GetScreenHeight())/GAME_HEIGHT)

    source: rl.Rectangle = { 0, 0, f32(target.texture.width), f32(-target.texture.height) }
    dest: rl.Rectangle = { (f32(rl.GetScreenWidth()) - (GAME_WIDTH*scale))*0.5, (f32(rl.GetScreenHeight()) - (GAME_HEIGHT*scale))*0.5, GAME_WIDTH*scale, GAME_HEIGHT*scale }
    rl.DrawTexturePro(target.texture, source, dest, { 0, 0 }, 0, rl.WHITE)

    rl.EndDrawing()
}

init :: proc() {
    run = true

    config_flags: rl.ConfigFlags = {.WINDOW_RESIZABLE, .VSYNC_HINT}
    when !ODIN_DEBUG {
        // Borderless "fullscreen" for release builds only. In debug builds we stay
        // a normal window: a TOPMOST window that's paused at a breakpoint can't
        // repaint and will cover (and block input to) the debugger.
        config_flags |= {.WINDOW_UNDECORATED, .WINDOW_TOPMOST}
    }

    rl.SetConfigFlags(config_flags)

    rl.InitWindow(INIT_WINDOW_WIDTH, INIT_WINDOW_HEIGHT, "Asterodins")
    rl.SetTargetFPS(60)

    rl.InitAudioDevice()

    main_font = rl.LoadFont("assets/fonts/minecraftia/Minecraftia.ttf")

    shoot_sound = rl.LoadSound("assets/sounds/laser.wav")
    explosion_sound = rl.LoadSound("assets/sounds/explosion.wav")
    thruster_sound = rl.LoadSound("assets/sounds/thruster_loud.wav")
    die_sound = rl.LoadSound("assets/sounds/die.wav")

    music = rl.LoadMusicStream("assets/sounds/bg_music_take1.wav")

    rl.SetMasterVolume(master_volume)

    //rl.PlayMusicStream(music)

    camera.zoom = 1.0
    //camera.offset = { f32(rl.GetRenderWidth() / 2), f32(rl.GetRenderHeight() / 2) }
    camera.target = player_pos

    // set up render texture for gameplay
    target = rl.LoadRenderTexture(GAME_WIDTH, GAME_HEIGHT) 
    rl.SetTextureFilter(target.texture, .BILINEAR)
}

simulate_start_screen :: proc() -> GameState {
    // Input
    if rl.IsKeyPressed(.ENTER) {
        reset()

        return .InGame
    }

    // Update
    when !ODIN_DEBUG {
        rl.SetWindowState({ .WINDOW_MAXIMIZED, .BORDERLESS_WINDOWED_MODE })
    }

    // Render
    rl.BeginTextureMode(target)
    rl.ClearBackground(BG_COLOR)

    draw_grid()

    score_bg : rl.Rectangle = {0, 0, 400, 200}
    rl.DrawRectanglePro(
        score_bg,
        {
            (GAME_WIDTH / 2) - (score_bg.width / 2), 
            (GAME_HEIGHT / 2) - (score_bg.height / 2),
        },
        0,
        BG_COLOR,
    )

    x : f32 = (GAME_WIDTH / 2)
    y : f32 = (GAME_HEIGHT / 2)
    draw_text("ASTERODINS", {x, y-100}, main_font, 196, .MiddleCenter, rl.WHITE)
    draw_text("Press Enter to Start", {x, y+200}, main_font, 72, .MiddleCenter, rl.WHITE)

    rl.EndTextureMode()

    draw_target()

    return .StartScreen
}

simulate_in_game :: proc() -> GameState {
    dt := rl.GetFrameTime()

    // Input 
    // TODO: move input into a struct
    input: [2]f32
    shooting: bool


    when ODIN_DEBUG {
        if rl.IsKeyPressed(.GRAVE) {
            debug_mode = !debug_mode
        }
    }

    if rl.IsKeyDown(.UP) || rl.IsKeyDown(.W) {
        input.y += 1
    }
    if rl.IsKeyDown(.LEFT) || rl.IsKeyDown(.A) {
        input.x -= 1
    }
    if rl.IsKeyDown(.RIGHT) || rl.IsKeyDown(.D) {
        input.x += 1
    }

    // volume controls
    if rl.IsKeyPressed(.J) {
        master_volume = master_volume > 0 ? master_volume - 0.25 : 0
        rl.SetMasterVolume(master_volume)
    }
    if rl.IsKeyPressed(.K) {
        master_volume = master_volume < 1 ? master_volume + 0.25 : 1
        rl.SetMasterVolume(master_volume)
    }


    // shooting input
    shooting = rl.IsKeyPressed(.SPACE)



    // Update State - Simulate
    player_dir_offset := input.x * PLAYER_ROT_SPEED * dt // Calc the amount in degrees the player should rotate
    player_dir += player_dir_offset // apply offset to accumulated player rotation
    player_dir_rad := la.to_radians(player_dir)

    player_force_dir : Vec2 = {0, 0}
    player_force_dir.x = input.y * la.cos(player_dir_rad)
    player_force_dir.y = input.y * la.sin(player_dir_rad)

    player_vel += player_force_dir * PLAYER_SPEED * dt

    // Cap player velocity
    player_vel_mag := la.length(player_vel)
    if player_vel_mag > PLAYER_MAX_VEL {
        // normalize the player velocity and multiply by max to clamp
        player_vel = la.normalize(player_vel) * PLAYER_MAX_VEL
    }

    // Apply friction when no input is held

    player_pos += player_vel

    // Screen wrap player when out of bounds
    wrapped_player_pos := calculate_screen_wrap(player_pos)
    player_pos = wrapped_player_pos

    //camera.target = la.lerp(camera.target, player_pos, dt * CAMERA_FOLLOW_SPEED)

    //scale := math.min(f32(rl.GetScreenWidth())/GAME_WIDTH, f32(rl.GetScreenHeight())/GAME_HEIGHT)
    //camera.offset = { () - (GAME_WIDTH*scale))*0.5, (f32(rl.GetScreenHeight()) - (GAME_HEIGHT*scale))*0.5 }
    camera.offset = { f32(target.texture.width / 2), f32(target.texture.height / 2) }

    //source: rl.Rectangle = { 0, 0, f32(target.texture.width), f32(-target.texture.height) }
    //dest: rl.Rectangle = { (, , GAME_WIDTH*scale, GAME_HEIGHT*scale }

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
            b.pos = player_pos + {la.cos(player_dir_rad), la.sin(player_dir_rad)} * 40

            b.vel.x = la.cos(player_dir_rad) * BULLET_VEL
            b.vel.y = la.sin(player_dir_rad) * BULLET_VEL

            has_shot = true

            rl.PlaySound(shoot_sound)
        }
    }

    // Calculate player bounds for collisions
    p1 : Vec2 = {(player_pos.x + 40), player_pos.y}
    p2 : Vec2 = {(player_pos.x - 20), (player_pos.y - 25)}
    p3 : Vec2 = {(player_pos.x - 20), (player_pos.y + 25)}

    p1_rot : Vec2 = apply_rotation(player_pos, p1, player_dir_rad)
    p2_rot : Vec2 = apply_rotation(player_pos, p2, player_dir_rad)
    p3_rot : Vec2 = apply_rotation(player_pos, p3, player_dir_rad)

    for &a, i in asteroids {
        a.pos += a.vel

        wrapped_pos := calculate_screen_wrap(a.pos, a.size)
        a.pos = wrapped_pos

        a.dir += a.ang_vel

        if num_asteroids_spawned < max_asteroids && a.active == false{
            num_asteroids_spawned += 1
            spawn_asteroid(&a, u64(i))
        }

        // collision detection
        if a.active {
            a_points := get_asteroid_points(a)
            for &b in bullets {
                if b.active {
                    // both entities are active, check collision
                    b_end: Vec2 = b.pos + la.normalize(b.vel) * BULLET_LENGTH
                    if rl.CheckCollisionPointPoly(b.pos, &a_points[0], 8) || rl.CheckCollisionPointPoly(b_end, &a_points[0], 8) {
                    //if rl.CheckCollisionCircleLine(a.pos, a.size, b.pos, b_end) {
                        a.active = false // TODO: death/split animation and particles
                        b.active = false
                        //num_asteroids_spawned -= 1

                        rl.PlaySound(explosion_sound)

                        new_size := a.size - 30

                        // split into two new asteroids
                        num_split := 0
                        if new_size >= 25 {
                            // get a reference to an inactive asteroid
                            for &inactive_asteroid, inactive_asteroid_index in asteroids {
                                if !inactive_asteroid.active {
                                    spawn_asteroid(&inactive_asteroid, u64(inactive_asteroid_index), new_size, a.pos)
                                    num_split += 1
                                    if num_split >=2 {
                                        break
                                    }
                                }
                            }

                        }

                        // asteroid chunk particles
                        num_chunks := 0
                        for &inactive_ac, inactive_ac_index in asteroid_chunks {
                            if !inactive_ac.active {
                                ac_size := rand.float32_range(10, 25)
                                spawn_asteroid_chunk(&inactive_ac, u64(inactive_ac_index), ac_size, a.pos)
                                num_chunks += 1
                                if num_chunks >= 10 {
                                    break
                                }
                            }
                        }

                        score += 100
                        
                        max_asteroids = (score / 100) / 5 + 1
                    }
                }
            }


            if rl.CheckCollisionPointPoly(p1_rot, &a_points[0], 8) ||
                rl.CheckCollisionPointPoly(p2_rot, &a_points[0], 8) ||
                rl.CheckCollisionPointPoly(p3_rot, &a_points[0], 8) {
                reset()

                rl.PlaySound(die_sound)
                return .GameOver
            }
        }
    }

    for &a in asteroid_chunks {
        a.pos += a.vel

        wrapped_pos := calculate_screen_wrap(a.pos, a.size)
        a.pos = wrapped_pos

        a.dir += a.ang_vel

        a.time_to_live -= dt

        if a.time_to_live < 0 {
            a.active = false
        }
    }

    for &t in thruster_chunks {
        t.pos += t.vel

        wrapped_pos := calculate_screen_wrap(t.pos, t.size)
        t.pos = wrapped_pos

        t.dir += t.ang_vel

        t.time_to_live -= dt

        if t.time_to_live < 0 && t.active {
            t.active = false
            num_thruster_chunks_active -= 1
        }
    }


    if input.y > 0 {
        if !rl.IsSoundPlaying(thruster_sound) do rl.PlaySound(thruster_sound)
        player_thruster += 15 
    } else { 
        if rl.IsSoundPlaying(thruster_sound) do rl.StopSound(thruster_sound)
        player_thruster -= 15 
    }

    if player_thruster < 0 {
        player_thruster = 0
    }

    if player_thruster > PLAYER_MAX_THRUSTER {
        player_thruster = PLAYER_MAX_THRUSTER
    }

    thruster_chunk_spawn_time -= dt

    if player_thruster > 0 && thruster_chunk_spawn_time < 0 && num_thruster_chunks_active < MAX_THRUSTER_CHUNKS {
        for &inactive_thruster, inactive_thruster_index in thruster_chunks {
            if !inactive_thruster.active {
                tc_size := rand.float32_range(10, 25)
                spawn_thruster_chunk(&inactive_thruster, u64(inactive_thruster_index), tc_size, player_pos, player_dir)
                num_thruster_chunks_active += 1
                thruster_chunk_spawn_time = DEFAULT_THRUSTER_CHUNK_SPAWN_TIME
                break
            }
        }
    }


    // Render
    rl.BeginTextureMode(target)
    rl.ClearBackground(BG_COLOR)

    rl.BeginMode2D(camera)

    draw_grid()

    draw_player(player_pos, player_dir_rad, player_thruster)

    for &b in bullets {
        if b.active {
            draw_bullet(b)
        }
    }

    for &a in asteroids {
        if a.active {
            draw_asteroid(a)
        }
    }

    for &a in asteroid_chunks {
        if a.active {
            draw_asteroid_chunk(a.pos, a.vel, a.dir, a.size, a.seed, a.time_to_live)
        }
    }

    for &t in thruster_chunks {
        if t.active {
            draw_asteroid_chunk(t.pos, t.vel, t.dir, t.size, t.seed, t.time_to_live)
        }
    }

    if debug_mode {
        rl.DrawCircleV(p1_rot, 10, rl.RED)
        rl.DrawCircleV(p2_rot, 10, rl.RED)
        rl.DrawCircleV(p3_rot, 10, rl.RED)

        rl.DrawCircleLinesV(player_pos, 150, rl.BLUE)

        for &a in asteroids {
            if a.active {
                rl.DrawCircleLinesV(a.pos, a.size, rl.PINK)
            }
        }
    }

    rl.EndMode2D()

    score_str := fmt.ctprintf("Score: %v", score)
    draw_text(score_str, {GAME_WIDTH / 2, 10}, main_font, 36, .TopCenter, rl.WHITE)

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
    num_active_asteroids := 0
    for &a in asteroids {
        if a.active {
            num_active_asteroids += 1
        }
    }
    debug_num_active_asteroids: DebugStatement = {
        label = "Num Active Asteroids: ",
        value = i32(num_active_asteroids),
    }
    debug_max_asteroids: DebugStatement = {
        label = "Max Asteroids: ",
        value = i32(max_asteroids),
    }
    debug_num_active_thruster_chunks: DebugStatement = {
        label = "Num active TCs: ",
        value = i32(num_thruster_chunks_active),
    }
    debug_master_volume: DebugStatement = {
        label = "Volume: ",
        value = f32(master_volume),
    }

    if debug_mode {
        draw_debug(debug_velocity, debug_shooting, debug_bullets, debug_num_active_asteroids, debug_max_asteroids, debug_num_active_thruster_chunks, debug_master_volume)
    }

    
    rl.EndTextureMode()
    draw_target()

    return .InGame
}

simulate_game_over :: proc() -> GameState {
    // Input
    if rl.IsKeyPressed(.ENTER) {
        reset()
        
        return .InGame
    }

    // Update

    // Render
    rl.BeginTextureMode(target)
    rl.ClearBackground(BG_COLOR)

    draw_grid()

    score_bg : rl.Rectangle = {0, 0, 400, 200}
    rl.DrawRectanglePro(
        score_bg,
        {
            (GAME_WIDTH / 2) - (score_bg.width / 2), 
            (GAME_HEIGHT / 2) - (score_bg.height / 2),
        },
        0,
        BG_COLOR,
    )

    x : f32 = GAME_WIDTH / 2
    y : f32 = GAME_HEIGHT / 2
    draw_text("GAME OVER", {x, y - 150}, main_font, 96, .MiddleCenter, rl.WHITE)
    draw_text(fmt.ctprintf("%v", score), {x, y}, main_font, 128, .MiddleCenter, rl.WHITE)
    draw_text("Press Enter to Start", {x, y + 175}, main_font, 48, .MiddleCenter, rl.WHITE)


    rl.EndTextureMode()
    draw_target()

    return .GameOver
}

simulate :: proc() {
    rl.UpdateMusicStream(music)

    switch current_state {
    case .StartScreen:
        current_state = simulate_start_screen()
    case .InGame:
        current_state = simulate_in_game()
    case .GameOver:
        current_state = simulate_game_over()
    }
}

fini :: proc() {
    rl.UnloadFont(main_font)
    rl.UnloadRenderTexture(target)

    rl.UnloadMusicStream(music)

    rl.UnloadSound(shoot_sound)
    rl.UnloadSound(explosion_sound)
    rl.UnloadSound(thruster_sound)
    rl.UnloadSound(die_sound)

    rl.CloseAudioDevice()

    rl.CloseWindow()
}


// In a web build, this is called when browser changes size. Remove the
// `rl.SetWindowSize` call if you don't want a resizable game.
parent_window_size_changed :: proc(w, h: int) {
	rl.SetWindowSize(c.int(w), c.int(h))
}

should_run :: proc() -> bool {
	when ODIN_OS != .JS {
		// Never run this proc in browser. It contains a 16 ms sleep on web!
		if rl.WindowShouldClose() {
			run = false
		}
	}

	return run
}
