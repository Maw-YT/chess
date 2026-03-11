# Chess Game (LÖVE2D)

A chess game built with the LÖVE2D (Love2D) game framework using Lua, with support for playing against the Stockfish chess engine.

## Project Structure

- `main.lua` - Entry point; state machine (menu / game), engine move polling
- `game.lua` - Core game logic and state management
- `board.lua` - Board representation and position validation
- `piece.lua` - Chess piece definitions
- `renderer.lua` - Rendering (board, pieces, status bar, overlays)
- `checkGame.lua` - Check / checkmate / stalemate detection
- `sounds.lua` - Sound effect management
- `promotionMenu.lua` - Pawn promotion UI
- `menuScreen.lua` - Start menu (mode, difficulty, color selection)
- `engine.lua` - Engine API: starts thread, sends positions, collects moves
- `engine_thread.lua` - Love2D worker thread; runs Stockfish via UCI using shell pipes
- `fen.lua` - Board → FEN conversion; UCI move → game coordinate parsing
- `conf.lua` - LÖVE2D window configuration (640×700)
- `assets/img/` - Chess piece PNG images (black and white)
- `assets/sounds/` - Sound effects (capture, castle, check, move, promote)

## Tech Stack

- **Language:** Lua 5.2
- **Framework:** LÖVE2D 11.5
- **Engine:** Stockfish 17 (UCI protocol over shell pipes)

## Features

- Human vs Human local play
- Human vs Stockfish (Easy / Medium / Hard / Max difficulty)
- Choose to play as White or Black
- Drag-and-drop piece movement
- Legal move highlighting
- Check / checkmate / stalemate detection
- Pawn promotion menu
- Castling
- "Engine thinking..." status bar indicator
- ESC key returns to main menu at any time

## Engine Communication

The engine runs in a Love2D worker thread (`engine_thread.lua`). Each move request:
1. Writes UCI commands to a temp file (position FEN + go movetime)
2. Pipes the file into Stockfish alongside a short sleep to keep stdin open
3. Captures Stockfish's stdout and parses the `bestmove` response
4. Returns the move to the main thread via a Love2D channel

## Workflow

- **Start application** — Runs `love .` with VNC output (desktop GUI)

## Notes

- XDG_RUNTIME_DIR warning is non-critical
- Audio (PipeWire) is not available in the VNC environment; game runs without sound
- lc0 is not available in the Nix channel; Stockfish is the only supported engine
