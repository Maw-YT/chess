# Chess Game (LÖVE2D)

A chess game built with the LÖVE2D (Love2D) game framework using Lua.

## Project Structure

- `main.lua` - Entry point; handles love callbacks (load, draw, mouse events)
- `game.lua` - Core game logic and state management
- `board.lua` - Board representation and position validation
- `piece.lua` - Chess piece definitions
- `renderer.lua` - Rendering logic for board and pieces
- `checkGame.lua` - Check/checkmate/stalemate detection
- `sounds.lua` - Sound effect management
- `promotionMenu.lua` - Pawn promotion UI
- `conf.lua` - LÖVE2D window configuration (640x640)
- `assets/img/` - Chess piece PNG images (black and white)
- `assets/sounds/` - Sound effects (capture, castle, check, move, promote)

## Tech Stack

- **Language:** Lua 5.2
- **Framework:** LÖVE2D 11.5

## Running

The game runs via `love .` in the project root. It displays via VNC in Replit.

## Workflow

- **Start application** - Runs `love .` with VNC output (desktop GUI)

## Notes

- XDG_RUNTIME_DIR warning is non-critical (environment variable not set in container)
- Audio (PipeWire) is not available in the VNC environment; game runs without sound
