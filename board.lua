local Board = {}

Board.initialBoard = {
    {"r", "n", "b", "q", "k", "b", "n", "r"},
    {"p", "p", "p", "p", "p", "p", "p", "p"},
    {"", "", "", "", "", "", "", ""},
    {"", "", "", "", "", "", "", ""},
    {"", "", "", "", "", "", "", ""},
    {"", "", "", "", "", "", "", ""},
    {"P", "P", "P", "P", "P", "P", "P", "P"},
    {"R", "N", "B", "Q", "K", "B", "N", "R"}
}

Board.castlingRights = {
    whiteKingside = true,
    whiteQueenside = true,
    blackKingside = true,
    blackQueenside = true
}

function Board.create()
    local board = {}
    for row = 1, 8 do
        board[row] = {}
        for col = 1, 8 do
            board[row][col] = Board.initialBoard[row][col]
        end
    end
    board.castlingRights = {
        whiteKingside = true,
        whiteQueenside = true,
        blackKingside = true,
        blackQueenside = true
    }
    return board
end

function Board.getPiece(board, row, col)
    if row < 1 or row > 8 or col < 1 or col > 8 then
        return nil
    end
    return board[row][col]
end

function Board.setPiece(board, row, col, piece)
    if row < 1 or row > 8 or col < 1 or col > 8 then
        return false
    end
    board[row][col] = piece
    return true
end

function Board.movePiece(board, fromRow, fromCol, toRow, toCol)
    local piece = board[fromRow][fromCol]
    local isKing = piece:lower() == "k"
    local isRook = piece:lower() == "r"
    local isWhite = piece == piece:upper()
    
    if isKing and math.abs(toCol - fromCol) == 2 then
        Board.performCastling(board, fromRow, fromCol, toCol, isWhite)
    else
        board[toRow][toCol] = piece
        board[fromRow][fromCol] = ""
        Board.updateCastlingRights(board, piece, fromRow, fromCol)
    end
end

function Board.performCastling(board, kingRow, fromCol, toCol, isWhite)
    board[kingRow][toCol] = isWhite and "K" or "k"
    board[kingRow][fromCol] = ""
    
    if toCol > fromCol then
        board[kingRow][6] = isWhite and "R" or "r"
        board[kingRow][8] = ""
    else
        board[kingRow][4] = isWhite and "R" or "r"
        board[kingRow][1] = ""
    end
end

function Board.updateCastlingRights(board, piece, row, col)
    local isKing = piece:lower() == "k"
    local isRook = piece:lower() == "r"
    local isWhite = piece == piece:upper()
    
    if isKing and isWhite then
        board.castlingRights.whiteKingside = false
        board.castlingRights.whiteQueenside = false
    elseif isKing and not isWhite then
        board.castlingRights.blackKingside = false
        board.castlingRights.blackQueenside = false
    elseif isRook and isWhite then
        if row == 8 and col == 1 then
            board.castlingRights.whiteQueenside = false
        elseif row == 8 and col == 8 then
            board.castlingRights.whiteKingside = false
        end
    elseif isRook and not isWhite then
        if row == 1 and col == 1 then
            board.castlingRights.blackQueenside = false
        elseif row == 1 and col == 8 then
            board.castlingRights.blackKingside = false
        end
    end
end

function Board.getCastlingRights(board)
    return board.castlingRights
end

function Board.isEmpty(board, row, col)
    return board[row][col] == ""
end

function Board.isPositionValid(row, col)
    return row >= 1 and row <= 8 and col >= 1 and col <= 8
end

function Board.getAllPieces(board, color)
    local pieces = {}
    for row = 1, 8 do
        for col = 1, 8 do
            local piece = board[row][col]
            if piece ~= "" then
                local Piece = require("piece")
                if Piece.getColor(piece) == color then
                    table.insert(pieces, {piece = piece, row = row, col = col})
                end
            end
        end
    end
    return pieces
end

return Board
