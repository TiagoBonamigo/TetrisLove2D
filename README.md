# TetrisLove2D

An NES-faithful Tetris clone built with Lua and [LÖVE (Love2D)](https://love2d.org/).

Replicates the look, feel, and mechanics of the original NES Tetris (NTSC), including its distinctive palette cycling, DAS input system, scoring, and gravity curve.

## Screenshots

*Coming soon*

## Features

- **NES-accurate timing** — Frame accumulator at 60.0988 Hz (NTSC)
- **Nintendo Rotation System (NRS)** — No wall kicks, rotation fails silently on collision
- **DAS input** — 16-frame initial delay, 6-frame auto-repeat
- **NES gravity curve** — Level 0 (48 frames/drop) to level 29+ (1 frame/drop)
- **Scoring** — 40/100/300/1200 × (level+1) for 1/2/3/4 lines; 1 point per soft-drop cell
- **10 color palettes** cycling every 10 levels with beveled NES-style blocks
- **NES random generator** — Roll 1-of-8, reroll once if duplicate (not 7-bag)
- **Line clear flash animation** and **game over curtain**
- **Level select** (0–19) on the title screen
- **Piece statistics** and **next piece preview**
- **Auto-pause** on window focus loss

## Controls

| Key | Action |
|---|---|
| ← → | Move left/right |
| ↓ | Soft drop |
| Z | Rotate counter-clockwise |
| X / ↑ | Rotate clockwise |
| Enter | Start / Pause |
| Escape | Quit |

## Requirements

- [LÖVE 11.4+](https://love2d.org/)

## Running

```bash
love .
```

Or on Windows, drag the project folder onto `love.exe`.

## Project Structure

```
├── conf.lua              -- Love2D config (768×720 window, 3× NES scale)
├── main.lua              -- Entry point
└── src/
    ├── constants.lua     -- Grid, speeds, colors, scoring tables
    ├── game.lua          -- Core gameplay loop
    ├── board.lua         -- 10×20 grid, collision, line clearing
    ├── piece.lua         -- 7 tetrominoes, NRS rotation, RNG
    ├── input.lua         -- DAS input handler
    ├── scoring.lua       -- Score, level progression, gravity lookup
    ├── renderer.lua      -- NES-style rendering
    ├── animation.lua     -- Line clear flash, game over curtain
    ├── audio.lua         -- SFX/music (with nil guards for missing files)
    └── states/
        ├── statemanager.lua  -- Stack-based state machine
        ├── title.lua         -- Title screen with level select
        └── playing.lua       -- Gameplay, pause, game over
```

## Adding Audio

Place sound files in `assets/sounds/` (move, rotate, drop, lineclear, tetris, levelup, gameover) and music in `assets/music/theme.ogg`. Supported formats: `.wav`, `.ogg`, `.mp3`.

## License

MIT
