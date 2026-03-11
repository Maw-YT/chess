local Piece = {}

-- Map characters to full names for easier logic
Piece.names = {
    p = "pawn", r = "rook", n = "knight", 
    b = "bishop", q = "queen", k = "king"
}

function Piece.isWhite(char)
    if char == "" then return nil end
    return char == char:upper()
end

function Piece.getColor(char)
    if char == "" then return nil end
    return Piece.isWhite(char) and "white" or "black"
end

return Piece