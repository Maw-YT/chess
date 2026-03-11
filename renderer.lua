local Renderer = {}

Renderer.tileSize    = 80
Renderer.boardWidth  = 640
Renderer.boardHeight = 640
Renderer.statusHeight = 60

Renderer.colors = {
    lightSquare     = {0.9, 0.9, 0.8},
    darkSquare      = {0.4, 0.5, 0.3},
    selection       = {1, 1, 0, 0.5},
    dragHighlight   = {1, 1, 1, 0.3},
    legalMoveDot    = {0, 0.8, 0, 0.6},
    captureDot      = {1, 0, 0, 0.6},
    castlingDot     = {0, 0, 1, 0.6},
    promotionDot    = {1, 0.5, 1, 0.6},
    checkHighlight  = {1, 0, 0, 0.7},
    checkmateOverlay = {0, 0, 0, 0.7},
    stalemateOverlay = {0.2, 0.2, 0.2, 0.7},
    statusBar       = {0.1, 0.1, 0.14},
    statusText      = {0.85, 0.85, 0.9},
    thinkingText    = {0.4, 0.85, 0.5},
}

Renderer.pieceNames = {
    p = "pawn",
    r = "rook",
    n = "knight",
    b = "bishop",
    q = "queen",
    k = "king",
}

Renderer.imageCache = {}

function Renderer.initialize()
    love.window.setMode(Renderer.boardWidth, Renderer.boardHeight + Renderer.statusHeight)
    love.window.setTitle("Chess Game")
end

function Renderer.getPieceImagePath(piece)
    if piece == "" then return nil end
    local Piece = require("piece")
    local isWhite   = Piece.isWhite(piece)
    local colorSuffix = isWhite and "w" or "b"
    local pieceType = piece:lower()
    local pieceName = Renderer.pieceNames[pieceType]
    return "assets/img/" .. pieceName .. "-" .. colorSuffix .. ".png"
end

function Renderer.loadPieceImage(imagePath)
    if Renderer.imageCache[imagePath] then
        return Renderer.imageCache[imagePath]
    end
    if love.filesystem.getInfo(imagePath) then
        local image = love.graphics.newImage(imagePath)
        Renderer.imageCache[imagePath] = image
        return image
    end
    return nil
end

function Renderer.drawSquare(row, col)
    local x, y = (col - 1) * Renderer.tileSize, (row - 1) * Renderer.tileSize
    if (row + col) % 2 == 0 then
        love.graphics.setColor(unpack(Renderer.colors.lightSquare))
    else
        love.graphics.setColor(unpack(Renderer.colors.darkSquare))
    end
    love.graphics.rectangle("fill", x, y, Renderer.tileSize, Renderer.tileSize)
end

function Renderer.drawPiece(row, col, piece)
    if piece == "" then return end
    local imagePath = Renderer.getPieceImagePath(piece)
    if not imagePath then return end
    local image = Renderer.loadPieceImage(imagePath)
    if not image then return end
    local x, y = (col - 1) * Renderer.tileSize, (row - 1) * Renderer.tileSize
    local imgW, imgH = image:getDimensions()
    local scaleX = Renderer.tileSize / imgW
    local scaleY = Renderer.tileSize / imgH
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, x, y, 0, scaleX, scaleY)
end

function Renderer.drawPieceAtPosition(piece, x, y)
    if piece == "" then return end
    local imagePath = Renderer.getPieceImagePath(piece)
    if not imagePath then return end
    local image = Renderer.loadPieceImage(imagePath)
    if not image then return end
    local imgW, imgH = image:getDimensions()
    local scaleX = Renderer.tileSize / imgW
    local scaleY = Renderer.tileSize / imgH
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, x, y, 0, scaleX, scaleY)
end

function Renderer.drawSelection(row, col)
    local x, y = (col - 1) * Renderer.tileSize, (row - 1) * Renderer.tileSize
    love.graphics.setColor(unpack(Renderer.colors.selection))
    love.graphics.rectangle("fill", x, y, Renderer.tileSize, Renderer.tileSize)
end

function Renderer.drawDragHighlight(row, col)
    local x, y = (col - 1) * Renderer.tileSize, (row - 1) * Renderer.tileSize
    love.graphics.setColor(unpack(Renderer.colors.dragHighlight))
    love.graphics.rectangle("fill", x, y, Renderer.tileSize, Renderer.tileSize)
end

function Renderer.drawLegalMoveDot(row, col, isCapture, isCastling, isPromotion)
    local centerX = (col - 0.5) * Renderer.tileSize
    local centerY = (row - 0.5) * Renderer.tileSize
    local dotSize = Renderer.tileSize * 0.15

    if isPromotion then
        love.graphics.setColor(unpack(Renderer.colors.promotionDot))
        dotSize = Renderer.tileSize * 0.25
    elseif isCastling then
        love.graphics.setColor(unpack(Renderer.colors.castlingDot))
        dotSize = Renderer.tileSize * 0.2
    elseif isCapture then
        love.graphics.setColor(unpack(Renderer.colors.captureDot))
    else
        love.graphics.setColor(unpack(Renderer.colors.legalMoveDot))
    end

    love.graphics.circle("fill", centerX, centerY, dotSize)
end

function Renderer.drawGameStateOverlay(gameState, currentTurn)
    if gameState == "normal" then return end

    local overlay = gameState == "checkmate" and Renderer.colors.checkmateOverlay
                                              or Renderer.colors.stalemateOverlay
    love.graphics.setColor(unpack(overlay))
    love.graphics.rectangle("fill", 0, 0, Renderer.boardWidth, Renderer.boardHeight)

    love.graphics.setColor(1, 1, 1, 1)
    local message = gameState == "checkmate"
        and (currentTurn == "white" and "Black wins!" or "White wins!")
        or "Draw by stalemate"
    love.graphics.printf(message,    0, Renderer.boardHeight / 2 - 40, Renderer.boardWidth, "center")
    love.graphics.printf(gameState:upper(), 0, Renderer.boardHeight / 2 + 20, Renderer.boardWidth, "center")

    love.graphics.setColor(0.7, 0.7, 0.8, 1)
    love.graphics.printf("Press ESC for menu", 0, Renderer.boardHeight / 2 + 60, Renderer.boardWidth, "center")
end

function Renderer.drawStatusBar(currentTurn, gameState, engineThinking, engineColor)
    local y = Renderer.boardHeight
    local h = Renderer.statusHeight

    love.graphics.setColor(unpack(Renderer.colors.statusBar))
    love.graphics.rectangle("fill", 0, y, Renderer.boardWidth, h)

    if gameState == "checkmate" or gameState == "stalemate" then
        return
    end

    if engineThinking then
        love.graphics.setColor(unpack(Renderer.colors.thinkingText))
        love.graphics.printf("Engine is thinking...", 0, y + h/2 - 9, Renderer.boardWidth, "center")
    else
        local turnLabel = currentTurn == "white" and "White to move" or "Black to move"
        local isEngine = engineColor and currentTurn == engineColor

        love.graphics.setColor(unpack(Renderer.colors.statusText))
        if isEngine then
            love.graphics.printf(turnLabel .. "  (Engine)", 0, y + h/2 - 9, Renderer.boardWidth, "center")
        else
            love.graphics.printf(turnLabel, 0, y + h/2 - 9, Renderer.boardWidth, "center")
        end
    end

    love.graphics.setColor(0.3, 0.3, 0.4, 1)
    love.graphics.printf("ESC = menu", 4, y + h - 16, Renderer.boardWidth - 8, "right")
end

function Renderer.render(board, selectedPiece, draggingPiece, legalMoves, gameState, currentTurn, engineThinking, engineColor)
    for row = 1, 8 do
        for col = 1, 8 do
            Renderer.drawSquare(row, col)
            if selectedPiece and selectedPiece.row == row and selectedPiece.col == col then
                Renderer.drawSelection(row, col)
            end
            if draggingPiece and draggingPiece.fromRow == row and draggingPiece.fromCol == col then
                Renderer.drawDragHighlight(row, col)
            end
        end
    end

    if legalMoves then
        for _, move in ipairs(legalMoves) do
            Renderer.drawLegalMoveDot(move.row, move.col, move.isCapture, move.isCastling, move.isPromotion)
        end
    end

    for row = 1, 8 do
        for col = 1, 8 do
            local piece = board[row][col]
            if draggingPiece and draggingPiece.fromRow == row and draggingPiece.fromCol == col then
            else
                Renderer.drawPiece(row, col, piece)
            end
        end
    end

    if draggingPiece then
        local piece = board[draggingPiece.fromRow][draggingPiece.fromCol]
        local x = draggingPiece.mouseX - Renderer.tileSize / 2
        local y = draggingPiece.mouseY - Renderer.tileSize / 2
        Renderer.drawPieceAtPosition(piece, x, y)
    end

    if gameState == "check" or gameState == "checkmate" then
        local CheckGame = require("checkGame")
        local kingRow, kingCol = CheckGame.findKing(board, currentTurn)
        if kingRow and kingCol then
            love.graphics.setColor(unpack(Renderer.colors.checkHighlight))
            local x, y = (kingCol - 1) * Renderer.tileSize, (kingRow - 1) * Renderer.tileSize
            love.graphics.rectangle("fill", x, y, Renderer.tileSize, Renderer.tileSize)
        end
    end

    if gameState == "checkmate" or gameState == "stalemate" then
        Renderer.drawGameStateOverlay(gameState, currentTurn)
    end

    Renderer.drawStatusBar(currentTurn, gameState, engineThinking, engineColor)
end

function Renderer.getSquareFromMouse(x, y)
    local col = math.floor(x / Renderer.tileSize) + 1
    local row = math.floor(y / Renderer.tileSize) + 1
    return row, col
end

return Renderer
