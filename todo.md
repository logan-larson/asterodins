
Current Tasks:
- [x] asteroids only spawn off screen
- [ ] asteroid split mechanic

if time permits:
- [ ] particle system for exploding asteroids
- [ ] particle system for thruster
    - liz says current thruster is sus


- [ ] compile to wasm and run in browser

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


- [ ] safe spawning zone around player for asteroids
- [ ] laser origin from tip of player

- [ ] fixed window position for game so I don't have to drag it into view
- [ ] game resolutions, set in an options menu

- [ ] player lives

- [ ] Mouse input
    - [ ] controls settings menu (keyboard only vs mouse vs controller)
    - [ ] Mouse to orient player
        - set max rotation speed to give the aiming some lag and ship mass
    - [ ] Mouse scroll to zoom camera
    - [ ] mouse left to shoot

Extended Cut
- [ ] 2D camera follow player
- [ ] Extract player config into separate file and read at runtime
- [ ] Pull new config values on start of a run (poor mans hot reload)
- [ ] Extract player init into procedure, generalize to entities??
- [ ] Screen resolutions and window types: full screen, initial window position
- [ ] Key rebinding and multiple inputs for 1 action e.g. Left arrow and A to turn left



