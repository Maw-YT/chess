local Renderer     = require("renderer")
local Game         = require("game")
local Sounds       = require("sounds")
local PromotionMenu = require("promotionMenu")
local Board        = require("board")
local Piece        = require("piece")
local Engine       = require("engine")
local MenuScreen   = require("menuScreen")
local FEN          = require("fen")

local appState = "menu"
local game     = nil
local engineStarted = false

MenuScreen.build()

local function startGame(opts)
    local engineColor = nil
    local engineKey   = nil
    local diffIndex   = 1

    if opts.mode == "engine" then
        engineColor = opts.playerColor == "white" and "black" or "white"
        engineKey   = opts.engineKey
        diffIndex   = opts.diffIndex
    end

    game = Game.create({
        engineColor = engineColor,
        engineKey   = engineKey,
        diffIndex   = diffIndex,
    })

    if engineKey then
        Engine.start()
        engineStarted = true
    else
        if engineStarted then
            Engine.stop()
            engineStarted = false
        end
    end

    appState = "game"
end

local function triggerEngineIfNeeded()
    if not game or game.gameOver or game.promotionPending then return end
    if not Game.isEngineTurn(game) then return end
    if Engine.isThinking() then return end

    local fen = FEN.boardToFEN(game.board, Game.getCurrentTurn(game))
    Engine.requestMove(game.engineKey, game.diffIndex, fen)
end

function love.load()
    Renderer.initialize()
    Sounds.initialize()
end

function love.update(dt)
    if appState ~= "game" then return end
    if not game.engineColor then return end
    if game.gameOver then return end
    if game.promotionPending then return end

    triggerEngineIfNeeded()

    local uciMove = Engine.pollMove()
    if uciMove then
        local fromRow, fromCol, toRow, toCol, promoPiece = FEN.uciToMove(uciMove)
        if fromRow then
            game.selectedPiece = { row = fromRow, col = fromCol }
            game.legalMoves    = {}

            if promoPiece then
                game.promotionPending = {
                    fromRow = fromRow,
                    fromCol = fromCol,
                    toRow   = toRow,
                    toCol   = toCol,
                    piece   = Board.getPiece(game.board, fromRow, fromCol),
                }
                Game.completePromotion(game, promoPiece)
            else
                Game.executeMove(game, fromRow, fromCol, toRow, toCol, nil)
                game.selectedPiece = nil
                game.legalMoves    = nil
            end
        end
    end
end

function love.draw()
    if appState == "menu" then
        MenuScreen.draw()
        return
    end

    local thinking = game.engineColor ~= nil and Engine.isThinking()
    Renderer.render(
        Game.getBoard(game),
        Game.getSelectedPiece(game),
        Game.getDraggingPiece(game),
        Game.getLegalMoves(game),
        Game.getGameState(game),
        Game.getCurrentTurn(game),
        thinking,
        game.engineColor
    )

    local promotionPending = Game.getPromotionPending(game)
    if promotionPending then
        PromotionMenu.draw(renderer)
    end
end

function love.mousepressed(x, y, button)
    if button ~= 1 then return end

    if appState == "menu" then
        MenuScreen.mousepressed(x, y)
        local opts = MenuScreen.pollStart()
        if opts then
            startGame(opts)
        end
        return
    end

    if Game.isGameOver(game) then
        if y > 640 then
            appState = "menu"
            MenuScreen.build()
            if engineStarted then
                Engine.stop()
                engineStarted = false
            end
        end
        return
    end

    if Game.isEngineTurn(game) then return end

    local promotionPending = Game.getPromotionPending(game)
    if promotionPending then
        local choice = PromotionMenu.handleMousePress(x, y)
        if choice then
            Game.completePromotion(game, choice)
            PromotionMenu.hide()
        end
        return
    end

    local row, col = Renderer.getSquareFromMouse(x, y)
    if Board.isPositionValid(row, col) then
        Game.startDrag(game, row, col, x, y)
    end
end

function love.mousemoved(x, y, dx, dy, istouch)
    if appState == "menu" then
        MenuScreen.mousemoved(x, y)
        return
    end

    if not Game.getPromotionPending(game) and not Game.isGameOver(game) then
        if not Game.isEngineTurn(game) then
            Game.updateDrag(game, x, y)
        end
    end
end

function love.mousereleased(x, y, button)
    if appState ~= "game" then return end
    if button == 1 and Game.getDraggingPiece(game)
    and not Game.getPromotionPending(game)
    and not Game.isGameOver(game)
    and not Game.isEngineTurn(game) then
        local row, col = Renderer.getSquareFromMouse(x, y)
        if Board.isPositionValid(row, col) then
            local result = Game.attemptDrop(game, row, col)
            if result == "promotion" then
                local promotionPending = Game.getPromotionPending(game)
                PromotionMenu.show(
                    promotionPending.toRow,
                    promotionPending.toCol,
                    Piece.isWhite(promotionPending.piece) and "white" or "black"
                )
            end
        else
            game.draggingPiece = nil
            game.selectedPiece = nil
            game.legalMoves    = nil
        end
    end
end

function love.keypressed(key)
    if key == "escape" then
        if appState == "game" then
            appState = "menu"
            MenuScreen.build()
            if engineStarted then
                Engine.stop()
                engineStarted = false
            end
        end
    end
end
