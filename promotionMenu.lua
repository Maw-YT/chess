local PromotionMenu = {}

PromotionMenu.isActive = false
PromotionMenu.row = 0
PromotionMenu.col = 0
PromotionMenu.color = "white"
PromotionMenu.options = {"queen", "rook", "bishop", "knight"}
PromotionMenu.selectedIndex = 0
PromotionMenu.pieceSymbols = {
    queen = "q",
    rook = "r", 
    bishop = "b",
    knight = "n"
}
PromotionMenu.pieceNames = {
    queen = "queen",
    rook = "rook", 
    bishop = "bishop",
    knight = "knight"
}

function PromotionMenu.show(row, col, color)
    PromotionMenu.isActive = true
    PromotionMenu.row = row
    PromotionMenu.col = col
    PromotionMenu.color = color
    PromotionMenu.selectedIndex = 0
end

function PromotionMenu.hide()
    PromotionMenu.isActive = false
end

function PromotionMenu.handleMousePress(x, y)
    if not PromotionMenu.isActive then return nil end
    
    local tileSize = 80
    local menuWidth = tileSize * 4
    local menuHeight = tileSize
    
    local startCol = (8 - menuWidth / tileSize) / 2 + 1
    local row = PromotionMenu.color == "white" and 1 or 8
    
    local menuY = (row - 1) * tileSize
    local menuX = (startCol - 1) * tileSize
    
    if x >= menuX and x < menuX + menuWidth and y >= menuY and y < menuY + menuHeight then
        local clickedIndex = math.floor((x - menuX) / tileSize) + 1
        if clickedIndex >= 1 and clickedIndex <= 4 then
            return PromotionMenu.options[clickedIndex]
        end
    end
    
    return nil
end

function PromotionMenu.draw(renderer)
    if not PromotionMenu.isActive then return end
    
    local tileSize = 80
    local row = PromotionMenu.color == "white" and 1 or 8
    
    local menuX = 2 * tileSize
    local menuY = (row - 1) * tileSize
    
    for i, pieceType in ipairs(PromotionMenu.options) do
        local x = menuX + (i - 1) * tileSize
        local y = menuY
        
        local symbol = PromotionMenu.pieceSymbols[pieceType]
        local isWhite = PromotionMenu.color == "white"
        local piece = isWhite and symbol:upper() or symbol:lower()
        
        local bgColor = i - 1 == PromotionMenu.selectedIndex and {0.2, 0.8, 0.2, 0.8} or {0.1, 0.1, 0.1, 0.9}
        love.graphics.setColor(unpack(bgColor))
        love.graphics.rectangle("fill", x, y, tileSize, tileSize)
        
        local imagePath = "assets/img/" .. PromotionMenu.pieceNames[pieceType] .. "-" .. (isWhite and "w" or "b") .. ".png"
        if love.filesystem.getInfo(imagePath) then
            local image = love.graphics.newImage(imagePath)
            local imgW, imgH = image:getDimensions()
            local scaleX = tileSize / imgW * 0.8
            local scaleY = tileSize / imgH * 0.8
            local offsetX = (tileSize - tileSize * 0.8) / 2
            local offsetY = (tileSize - tileSize * 0.8) / 2
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(image, x + offsetX, y + offsetY, 0, scaleX, scaleY)
        end
    end
    
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("Choose promotion piece:", 0, menuY - 30, 640, "center")
end

return PromotionMenu