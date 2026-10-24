
Foundations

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

- [ ] collisions between player and asteroids
- [ ] asteroid split mechanic
- [ ] safe spawning zone around player for asteroids
- [ ] asteroids only spawn off screen
- [ ] Game Loop
    - [ ] 
    - [ ] reset game state
- [ ] laser origin from tip of player

- [ ] Score
    - [ ] increase score for shooting asteroids
    - [ ] max asteroids is based on score
- [ ] Visuals
    - [ ] grid/blueprint style background
    - [ ] make player look like the asteroids
    - [ ] add tail to player
    - [ ] thruster visuals
    - [ ] particle system for exploding asteroids
    - [ ] make player look handdrawn
    - [ ] make asteroids non-uniform in shape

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



