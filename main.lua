local Renderer = require("renderer")
local Game = require("game")
local Sounds = require("sounds")
local PromotionMenu = require("promotionMenu")
local Board = require("board")
local Piece = require("piece")

local game = Game.create()

function love.load()
    Renderer.initialize()
    Sounds.initialize()
end

function love.draw()
    Renderer.render(Game.getBoard(game), Game.getSelectedPiece(game), Game.getDraggingPiece(game), Game.getLegalMoves(game), Game.getGameState(game), Game.getCurrentTurn(game))
    
    local promotionPending = Game.getPromotionPending(game)
    if promotionPending then
        PromotionMenu.draw(renderer)
    end
    
    love.graphics.printf(love.timer.getFPS(),0,0,40,"center")
end

function love.mousepressed(x, y, button)
    if button == 1 then
        if Game.isGameOver(game) then return end
        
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
end

function love.mousemoved(x, y, dx, dy, istouch)
    if not Game.getPromotionPending(game) and not Game.isGameOver(game) then
        Game.updateDrag(game, x, y)
    end
end

function love.mousereleased(x, y, button)
    if button == 1 and Game.getDraggingPiece(game) and not Game.getPromotionPending(game) and not Game.isGameOver(game) then
        local row, col = Renderer.getSquareFromMouse(x, y)
        if Board.isPositionValid(row, col) then
            local result = Game.attemptDrop(game, row, col)
            if result == "promotion" then
                local promotionPending = Game.getPromotionPending(game)
                PromotionMenu.show(promotionPending.toRow, promotionPending.toCol, Piece.isWhite(promotionPending.piece) and "white" or "black")
            end
        else
            game.draggingPiece = nil
            game.selectedPiece = nil
            game.legalMoves = nil
        end
    end
end
