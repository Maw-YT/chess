local Piece = require("piece")
local CheckGame = {}

function CheckGame.isPathClear(board, startRow, startCol, endRow, endCol)
    local dRow = endRow - startRow
    local dCol = endCol - startCol
    
    local stepRow = dRow == 0 and 0 or (dRow / math.abs(dRow))
    local stepCol = dCol == 0 and 0 or (dCol / math.abs(dCol))
    
    local currRow = startRow + stepRow
    local currCol = startCol + stepCol
    
    while currRow ~= endRow or currCol ~= endCol do
        if board[currRow][currCol] ~= "" then
            return false
        end
        currRow = currRow + stepRow
        currCol = currCol + stepCol
    end
    return true
end

function CheckGame.findKing(board, color)
    local kingPiece = color == "white" and "K" or "k"
    for row = 1, 8 do
        for col = 1, 8 do
            if board[row][col] == kingPiece then
                return row, col
            end
        end
    end
    return nil, nil
end

function CheckGame.isSquareAttacked(board, row, col, defendingColor)
    local attackingColor = defendingColor == "white" and "black" or "white"
    
    for r = 1, 8 do
        for c = 1, 8 do
            local piece = board[r][c]
            if piece ~= "" then
                local pieceColor = Piece.isWhite(piece) and "white" or "black"
                if pieceColor == attackingColor then
                    if CheckGame.canPieceAttack(board, r, c, row, col) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function CheckGame.isKingInCheck(board, color)
    local kingRow, kingCol = CheckGame.findKing(board, color)
    if not kingRow or not kingCol then return false end
    return CheckGame.isSquareAttacked(board, kingRow, kingCol, color)
end

function CheckGame.canPieceAttack(board, fromRow, fromCol, toRow, toCol)
    local piece = board[fromRow][fromCol]
    local pType = piece:lower()
    local dx = toCol - fromCol
    local dy = toRow - fromRow
    local absDx, absDy = math.abs(dx), math.abs(dy)
    
    if pType == "n" then
        return (absDx == 2 and absDy == 1) or (absDx == 1 and absDy == 2)
    elseif pType == "r" then
        if dx == 0 or dy == 0 then
            return CheckGame.isPathClear(board, fromRow, fromCol, toRow, toCol)
        end
    elseif pType == "b" then
        if absDx == absDy then
            return CheckGame.isPathClear(board, fromRow, fromCol, toRow, toCol)
        end
    elseif pType == "q" then
        if dx == 0 or dy == 0 or absDx == absDy then
            return CheckGame.isPathClear(board, fromRow, fromCol, toRow, toCol)
        end
    elseif pType == "k" then
        return absDx <= 1 and absDy <= 1
    elseif pType == "p" then
        local isWhite = Piece.isWhite(piece)
        local direction = isWhite and -1 or 1
        if absDx == 1 and dy == direction then
            return true
        end
    end
    return false
end

function CheckGame.canCastle(board, kingRow, kingCol, side)
    local king = board[kingRow][kingCol]
    local kingColor = Piece.isWhite(king) and "white" or "black"
    local rights = board.castlingRights
    
    if kingColor == "white" then
        if side == "kingside" and not rights.whiteKingside then return false end
        if side == "queenside" and not rights.whiteQueenside then return false end
    else
        if side == "kingside" and not rights.blackKingside then return false end
        if side == "queenside" and not rights.blackQueenside then return false end
    end
    
    if CheckGame.isSquareAttacked(board, kingRow, kingCol, kingColor) then return false end
    
    if kingColor == "white" and kingRow ~= 8 then return false end
    if kingColor == "black" and kingRow ~= 1 then return false end
    
    if side == "kingside" then
        local rook = board[kingRow][8]
        if rook:lower() ~= "r" then return false end
        local rookColor = Piece.isWhite(rook) and "white" or "black"
        if rookColor ~= kingColor then return false end
        
        if not CheckGame.isPathClear(board, kingRow, kingCol, kingRow, 7) then return false end
        
        if CheckGame.isSquareAttacked(board, kingRow, 6, kingColor) then return false end
        if CheckGame.isSquareAttacked(board, kingRow, 7, kingColor) then return false end
        
        return true
    else
        local rook = board[kingRow][1]
        if rook:lower() ~= "r" then return false end
        local rookColor = Piece.isWhite(rook) and "white" or "black"
        if rookColor ~= kingColor then return false end
        
        if not CheckGame.isPathClear(board, kingRow, kingCol, kingRow, 3) then return false end
        
        if CheckGame.isSquareAttacked(board, kingRow, 3, kingColor) then return false end
        if CheckGame.isSquareAttacked(board, kingRow, 4, kingColor) then return false end
        
        return true
    end
end

function CheckGame.hasLegalMoves(board, color)
    for fromRow = 1, 8 do
        for fromCol = 1, 8 do
            local piece = board[fromRow][fromCol]
            if piece ~= "" then
                local pieceColor = Piece.isWhite(piece) and "white" or "black"
                if pieceColor == color then
                    for toRow = 1, 8 do
                        for toCol = 1, 8 do
                            if CheckGame.isValidMove(board, fromRow, fromCol, toRow, toCol) then
                                local tempBoard = CheckGame.simulateMove(board, fromRow, fromCol, toRow, toCol)
                                if not CheckGame.isKingInCheck(tempBoard, color) then
                                    return true
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

function CheckGame.simulateMove(board, fromRow, fromCol, toRow, toCol)
    local tempBoard = {}
    for row = 1, 8 do
        tempBoard[row] = {}
        for col = 1, 8 do
            tempBoard[row][col] = board[row][col]
        end
    end
    tempBoard.castlingRights = board.castlingRights
    
    local piece = tempBoard[fromRow][fromCol]
    tempBoard[toRow][toCol] = piece
    tempBoard[fromRow][fromCol] = ""
    
    return tempBoard
end

function CheckGame.getGameState(board, currentTurn)
    local inCheck = CheckGame.isKingInCheck(board, currentTurn)
    local hasLegalMoves = CheckGame.hasLegalMoves(board, currentTurn)
    
    if inCheck and not hasLegalMoves then
        return "checkmate"
    elseif not inCheck and not hasLegalMoves then
        return "stalemate"
    elseif inCheck then
        return "check"
    else
        return "normal"
    end
end

function CheckGame.isValidMove(board, startRow, startCol, endRow, endCol)
    local piece = board[startRow][startCol]
    local target = board[endRow][endCol]
    local pType = piece:lower()
    
    local dx = endCol - startCol
    local dy = endRow - startRow
    local absDx, absDy = math.abs(dx), math.abs(dy)

    if target ~= "" and Piece.isWhite(piece) == Piece.isWhite(target) then
        return false
    end

    if pType == "n" then
        return (absDx == 2 and absDy == 1) or (absDx == 1 and absDy == 2)

    elseif pType == "r" then
        if dx == 0 or dy == 0 then
            return CheckGame.isPathClear(board, startRow, startCol, endRow, endCol)
        end

    elseif pType == "b" then
        if absDx == absDy then
            return CheckGame.isPathClear(board, startRow, startCol, endRow, endCol)
        end

    elseif pType == "q" then
        if dx == 0 or dy == 0 or absDx == absDy then
            return CheckGame.isPathClear(board, startRow, startCol, endRow, endCol)
        end

    elseif pType == "k" then
        if absDx == 2 and dy == 0 then
            return CheckGame.canCastle(board, startRow, startCol, dx > 0 and "kingside" or "queenside")
        end
        return absDx <= 1 and absDy <= 1

    elseif pType == "p" then
        local direction = Piece.isWhite(piece) and -1 or 1
        if dx == 0 and dy == direction and target == "" then return true end
        if absDx == 1 and dy == direction and target ~= "" then return true end
        local startRank = Piece.isWhite(piece) and 7 or 2
        if dx == 0 and dy == 2 * direction and startRow == startRank and target == "" then
            return board[startRow + direction][startCol] == ""
        end
    end

    return false
end

return CheckGame