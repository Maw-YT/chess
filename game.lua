local Board     = require("board")
local CheckGame = require("checkGame")
local Piece     = require("piece")

local Game = {}

Game.turns = {"white", "black"}

function Game.create(options)
    options = options or {}
    local game = {}
    game.board           = Board.create()
    game.selectedPiece   = nil
    game.turnIndex       = 1
    game.draggingPiece   = nil
    game.legalMoves      = nil
    game.promotionPending = nil
    game.gameState       = "normal"
    game.gameOver        = false
    game.engineColor     = options.engineColor  or nil
    game.engineKey       = options.engineKey    or nil
    game.diffIndex       = options.diffIndex    or 1
    return game
end

function Game.getCurrentTurn(game)
    return Game.turns[game.turnIndex]
end

function Game.isEngineTurn(game)
    if not game.engineColor then return false end
    return Game.getCurrentTurn(game) == game.engineColor
end

function Game.switchTurn(game)
    game.turnIndex = game.turnIndex == 1 and 2 or 1
end

function Game.updateGameState(game)
    local currentTurn = Game.getCurrentTurn(game)
    game.gameState = CheckGame.getGameState(game.board, currentTurn)

    if game.gameState == "checkmate" or game.gameState == "stalemate" then
        game.gameOver = true
    end
end

function Game.isPromotionMove(piece, fromRow, toRow)
    if piece:lower() ~= "p" then return false end
    local isWhite = Piece.isWhite(piece)
    if isWhite and toRow == 1 then return true end
    if not isWhite and toRow == 8 then return true end
    return false
end

function Game.isCastlingMove(piece, fromCol, toCol)
    if piece:lower() ~= "k" then return false end
    return math.abs(toCol - fromCol) == 2
end

function Game.calculateLegalMoves(game, row, col)
    local moves = {}
    local piece = Board.getPiece(game.board, row, col)

    if not piece or piece == "" then
        return moves
    end

    for targetRow = 1, 8 do
        for targetCol = 1, 8 do
            if CheckGame.isValidMove(game.board, row, col, targetRow, targetCol) then
                local tempBoard  = CheckGame.simulateMove(game.board, row, col, targetRow, targetCol)
                local pieceColor = Piece.getColor(piece)

                if not CheckGame.isKingInCheck(tempBoard, pieceColor) then
                    local targetPiece = Board.getPiece(game.board, targetRow, targetCol)
                    local isCapture   = targetPiece ~= "" and Piece.isWhite(targetPiece) ~= Piece.isWhite(piece)
                    local isCastling  = Game.isCastlingMove(piece, col, targetCol)
                    local isPromotion = Game.isPromotionMove(piece, row, targetRow)
                    table.insert(moves, {
                        row         = targetRow,
                        col         = targetCol,
                        isCapture   = isCapture,
                        isCastling  = isCastling,
                        isPromotion = isPromotion,
                    })
                end
            end
        end
    end

    return moves
end

function Game.selectPiece(game, row, col)
    local piece = Board.getPiece(game.board, row, col)
    if piece and piece ~= "" then
        if Piece.getColor(piece) == Game.getCurrentTurn(game) then
            game.selectedPiece = {row = row, col = col}
            game.legalMoves    = Game.calculateLegalMoves(game, row, col)
            return true
        end
    end
    return false
end

function Game.startDrag(game, row, col, mouseX, mouseY)
    local piece = Board.getPiece(game.board, row, col)
    if piece and piece ~= "" then
        if Piece.getColor(piece) == Game.getCurrentTurn(game) then
            game.draggingPiece = {
                fromRow = row,
                fromCol = col,
                mouseX  = mouseX,
                mouseY  = mouseY,
                piece   = piece,
            }
            game.selectedPiece = {row = row, col = col}
            game.legalMoves    = Game.calculateLegalMoves(game, row, col)
            return true
        end
    end
    return false
end

function Game.updateDrag(game, mouseX, mouseY)
    if game.draggingPiece then
        game.draggingPiece.mouseX = mouseX
        game.draggingPiece.mouseY = mouseY
    end
end

function Game.executeMove(game, fromRow, fromCol, toRow, toCol, promotionChoice)
    local piece      = Board.getPiece(game.board, fromRow, fromCol)
    local isCastling = Game.isCastlingMove(piece, fromCol, toCol)
    local targetPiece = Board.getPiece(game.board, toRow, toCol)
    local isCapture  = targetPiece ~= ""
    local isPromotion = Game.isPromotionMove(piece, fromRow, toRow)

    Board.movePiece(game.board, fromRow, fromCol, toRow, toCol)

    if isPromotion and promotionChoice then
        local isWhite = Piece.isWhite(piece)
        local promotionPieces = {
            queen  = isWhite and "Q" or "q",
            rook   = isWhite and "R" or "r",
            bishop = isWhite and "B" or "b",
            knight = isWhite and "N" or "n",
        }
        Board.setPiece(game.board, toRow, toCol, promotionPieces[promotionChoice])
    end

    local Sounds       = require("sounds")
    local opponentColor = Game.getCurrentTurn(game)
    local isCheck      = CheckGame.isKingInCheck(game.board, opponentColor)

    if isCastling then
        Sounds.play("castle")
    elseif isPromotion then
        Sounds.play("promote")
    elseif isCheck then
        Sounds.play("move-check")
    elseif isCapture then
        Sounds.play("capture")
    else
        Sounds.play("move-self")
    end

    Game.switchTurn(game)
    Game.updateGameState(game)
end

function Game.attemptMove(game, toRow, toCol)
    if not game.selectedPiece then return false end

    local fromRow = game.selectedPiece.row
    local fromCol = game.selectedPiece.col

    if not CheckGame.isValidMove(game.board, fromRow, fromCol, toRow, toCol) then
        game.selectedPiece = nil
        game.legalMoves    = nil
        return false
    end

    local piece      = Board.getPiece(game.board, fromRow, fromCol)
    local pieceColor = Piece.getColor(piece)
    local tempBoard  = CheckGame.simulateMove(game.board, fromRow, fromCol, toRow, toCol)

    if CheckGame.isKingInCheck(tempBoard, pieceColor) then
        game.selectedPiece = nil
        game.legalMoves    = nil
        return false
    end

    if Game.isPromotionMove(piece, fromRow, toRow) then
        game.promotionPending = {
            fromRow = fromRow,
            fromCol = fromCol,
            toRow   = toRow,
            toCol   = toCol,
            piece   = piece,
        }
        return "promotion"
    end

    Game.executeMove(game, fromRow, fromCol, toRow, toCol, nil)
    game.selectedPiece = nil
    game.legalMoves    = nil
    return true
end

function Game.attemptDrop(game, toRow, toCol)
    if not game.draggingPiece then return false end

    local fromRow = game.draggingPiece.fromRow
    local fromCol = game.draggingPiece.fromCol

    if not CheckGame.isValidMove(game.board, fromRow, fromCol, toRow, toCol) then
        game.draggingPiece = nil
        game.selectedPiece = nil
        game.legalMoves    = nil
        return false
    end

    local piece      = Board.getPiece(game.board, fromRow, fromCol)
    local pieceColor = Piece.getColor(piece)
    local tempBoard  = CheckGame.simulateMove(game.board, fromRow, fromCol, toRow, toCol)

    if CheckGame.isKingInCheck(tempBoard, pieceColor) then
        game.draggingPiece = nil
        game.selectedPiece = nil
        game.legalMoves    = nil
        return false
    end

    if Game.isPromotionMove(piece, fromRow, toRow) then
        game.promotionPending = {
            fromRow = fromRow,
            fromCol = fromCol,
            toRow   = toRow,
            toCol   = toCol,
            piece   = piece,
        }
        return "promotion"
    end

    Game.executeMove(game, fromRow, fromCol, toRow, toCol, nil)
    game.draggingPiece = nil
    game.selectedPiece = nil
    game.legalMoves    = nil
    return true
end

function Game.completePromotion(game, choice)
    if not game.promotionPending then return false end

    local pending = game.promotionPending
    Game.executeMove(game, pending.fromRow, pending.fromCol, pending.toRow, pending.toCol, choice)
    game.promotionPending = nil
    game.draggingPiece    = nil
    game.selectedPiece    = nil
    game.legalMoves       = nil
    return true
end

function Game.handleClick(game, x, y)
    local Renderer = require("renderer")
    local row, col = Renderer.getSquareFromMouse(x, y)

    if not Board.isPositionValid(row, col) then
        game.selectedPiece = nil
        game.legalMoves    = nil
        return false
    end

    if game.selectedPiece then
        local result = Game.attemptMove(game, row, col)
        if result == "promotion" then
            return "promotion"
        elseif result == false then
            Game.selectPiece(game, row, col)
        end
        return result
    else
        return Game.selectPiece(game, row, col)
    end
end

function Game.getBoard(game)         return game.board end
function Game.getSelectedPiece(game) return game.selectedPiece end
function Game.getDraggingPiece(game) return game.draggingPiece end
function Game.getLegalMoves(game)    return game.legalMoves end
function Game.getPromotionPending(game) return game.promotionPending end
function Game.getGameState(game)     return game.gameState end
function Game.isGameOver(game)       return game.gameOver end

return Game
