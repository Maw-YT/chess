local FEN = {}

function FEN.boardToFEN(board, currentTurn)
    local ranks = {}
    for row = 1, 8 do
        local rank = ""
        local empty = 0
        for col = 1, 8 do
            local piece = board[row][col]
            if piece == "" then
                empty = empty + 1
            else
                if empty > 0 then
                    rank = rank .. empty
                    empty = 0
                end
                rank = rank .. piece
            end
        end
        if empty > 0 then
            rank = rank .. empty
        end
        table.insert(ranks, rank)
    end

    local fen = table.concat(ranks, "/")

    fen = fen .. " " .. (currentTurn == "white" and "w" or "b")

    local cr = board.castlingRights
    local castling = ""
    if cr.whiteKingside  then castling = castling .. "K" end
    if cr.whiteQueenside then castling = castling .. "Q" end
    if cr.blackKingside  then castling = castling .. "k" end
    if cr.blackQueenside then castling = castling .. "q" end
    if castling == "" then castling = "-" end
    fen = fen .. " " .. castling

    fen = fen .. " - 0 1"

    return fen
end

function FEN.uciToMove(uciMove)
    if not uciMove or #uciMove < 4 then return nil end

    local fromFile = uciMove:sub(1, 1)
    local fromRank = tonumber(uciMove:sub(2, 2))
    local toFile   = uciMove:sub(3, 3)
    local toRank   = tonumber(uciMove:sub(4, 4))
    local promo    = uciMove:sub(5, 5)

    local fromCol = string.byte(fromFile) - string.byte("a") + 1
    local fromRow = 9 - fromRank
    local toCol   = string.byte(toFile) - string.byte("a") + 1
    local toRow   = 9 - toRank

    local promoMap = { q = "queen", r = "rook", b = "bishop", n = "knight" }
    local promotionPiece = (promo ~= "" and promoMap[promo]) or nil

    return fromRow, fromCol, toRow, toCol, promotionPiece
end

return FEN
