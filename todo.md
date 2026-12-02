
Current Tasks:

2026-12-01
- [x] sounds: shooting, asteroid collision, game over, start music
- [x] particle system for thruster
- [x] better collision detection for asteroids, use actual shape instead of circle

2026-11-30
- [x] fix game resolution for desktop release

2026-11-17
- [x] game resolutions fixes on WASM build

2026-11-12
- [x] compile to wasm and run in browser

2026-11-10
- [x] fix difficulty ramp
- [x] safe spawning zone around player for asteroids

2026-11-04
- [x] change font and color to white
- [x] center text better

2026-11-02
- [x] multiple inputs for 1 action e.g. Left arrow and A to turn left
- [x] rotate asteroids
- [x] laser origin from tip of player
- [x] particle system for exploding asteroids

2026-10-31
- [x] Game Loop
    - [x] start screen/text
    - [x] game over screen
- [x] collisions between player and asteroids
    - reset game state
- [x] Score
    - [x] increase score for shooting asteroids
    - [x] max asteroids is based on score
    - [x] show score in game over text
- [x] asteroids only spawn off screen
- [x] asteroid split mechanic
- [x] initial asteroids spawn big

2026-10-26
- [x] reset game state

2026-10-24
- [x] grid/blueprint style background
- [x] thruster visuals
- [x] make asteroids non-uniform in shape

Prehistoric:
- [x] Drawing player
- [x] Moving player with arrow keys (W/Up = forward, S/Down = backward)
- [x] Orienting player (A/D, Left/Right)
    - [x] arrow keys
- [x] Giving player velocity for momentum based movement
- [x] Screen wrap
- [x] Shooting
    - [x] space input
    - [x] spawn laser
    - [x] move laser toward player direction
    - [?] use player momentum to calc laser velo
- [x] Asteroids
    - [x] spawning
    - [x] velocity
    - [x] bullet collision destroy
    - [x] make player look like the asteroids
    - [x] add tail to player

Backlog
essential:

cleanup:

juice:
- [ ] hand drawn fill to player and asteroids


Extended Cut
transition after point threshhold:
- [ ] show more in front of player based on velocity direction
- [x] 2D camera follow player
    - [ ] triggered by score threshold
- [ ] zoom out when moving faster
- [ ] infinite canvas and no screen wrap
    - [ ] 



