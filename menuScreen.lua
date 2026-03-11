local Engine = require("engine")

local MenuScreen = {}

local W = 640
local H = 700

local state = {
    mode       = "human",
    engineKey  = "stockfish",
    diffIndex  = 2,
    playerColor = "white",
}

local buttons = {}

local function makeButton(label, x, y, w, h, action)
    return { label = label, x = x, y = y, w = w, h = h, action = action, hover = false }
end

local function clearButtons()
    buttons = {}
end

local function addButton(label, x, y, w, h, action)
    table.insert(buttons, makeButton(label, x, y, w, h, action))
end

local function isSelected(key, value)
    return state[key] == value
end

function MenuScreen.build()
    clearButtons()

    local cx = W / 2
    local bw, bh = 200, 44
    local bw2, bh2 = 90, 36
    local gap = 12

    addButton("Human vs Human", cx - bw/2, 150, bw, bh, function()
        state.mode = "human"
    end)
    addButton("vs Stockfish", cx - bw/2, 150 + bh + gap, bw, bh, function()
        state.mode = "engine"
        state.engineKey = "stockfish"
    end)

    local diffLabels = {}
    for i, d in ipairs(Engine.DIFFICULTIES) do
        diffLabels[i] = d.label
    end
    local totalDiffW = #diffLabels * (bw2 + gap) - gap
    for i, label in ipairs(diffLabels) do
        local x = cx - totalDiffW/2 + (i-1)*(bw2+gap)
        addButton(label, x, 320, bw2, bh2, function()
            state.diffIndex = i
        end)
    end

    addButton("Play as White", cx - bw/2 - gap/2, 400, bw/2 - gap/2, bh2, function()
        state.playerColor = "white"
    end)
    addButton("Play as Black", cx + gap/2, 400, bw/2 - gap/2, bh2, function()
        state.playerColor = "black"
    end)

    addButton("START GAME", cx - bw/2, 490, bw, bh, function()
        state._start = true
    end)
end

function MenuScreen.draw()
    love.graphics.setColor(0.12, 0.12, 0.18, 1)
    love.graphics.rectangle("fill", 0, 0, W, H)

    love.graphics.setColor(0.9, 0.85, 0.6, 1)
    love.graphics.printf("CHESS", 0, 50, W, "center")

    love.graphics.setColor(0.6, 0.6, 0.7, 1)
    love.graphics.printf("Select Game Mode", 0, 115, W, "center")

    local engineMode = state.mode == "engine"

    for _, btn in ipairs(buttons) do
        local selected = false
        local dimmed = false

        if btn.label == "Human vs Human" then
            selected = state.mode == "human"
        elseif btn.label == "vs Stockfish" then
            selected = state.mode == "engine" and state.engineKey == "stockfish"
        elseif btn.label == "Play as White" then
            selected = state.playerColor == "white"
            dimmed   = not engineMode
        elseif btn.label == "Play as Black" then
            selected = state.playerColor == "black"
            dimmed   = not engineMode
        elseif btn.label == "START GAME" then
            selected = false
        else
            for i, d in ipairs(Engine.DIFFICULTIES) do
                if btn.label == d.label then
                    selected = state.diffIndex == i
                    dimmed   = not engineMode
                    break
                end
            end
        end

        local alpha = dimmed and 0.35 or 1.0

        if selected then
            love.graphics.setColor(0.3, 0.65, 0.35, alpha)
        elseif btn.label == "START GAME" then
            love.graphics.setColor(0.2, 0.45, 0.7, alpha)
        elseif btn.hover and not dimmed then
            love.graphics.setColor(0.28, 0.28, 0.38, alpha)
        else
            love.graphics.setColor(0.18, 0.18, 0.26, alpha)
        end
        love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, 6, 6)

        if selected then
            love.graphics.setColor(0.6, 1.0, 0.6, alpha)
        elseif btn.label == "START GAME" then
            love.graphics.setColor(0.85, 0.95, 1.0, alpha)
        else
            love.graphics.setColor(0.85, 0.85, 0.9, alpha)
        end
        love.graphics.printf(btn.label, btn.x, btn.y + btn.h/2 - 9, btn.w, "center")
    end

    if engineMode then
        love.graphics.setColor(0.55, 0.55, 0.65, 1)
        love.graphics.printf("Difficulty", 0, 292, W, "center")
        love.graphics.printf("Play as", 0, 372, W, "center")
    end
end

function MenuScreen.mousemoved(x, y)
    for _, btn in ipairs(buttons) do
        btn.hover = x >= btn.x and x <= btn.x + btn.w
                and y >= btn.y and y <= btn.y + btn.h
    end
end

function MenuScreen.mousepressed(x, y)
    for _, btn in ipairs(buttons) do
        if x >= btn.x and x <= btn.x + btn.w
        and y >= btn.y and y <= btn.y + btn.h then
            local dimmed = false
            local engineMode = state.mode == "engine"
            if not engineMode then
                if btn.label == "Play as White" or btn.label == "Play as Black" then
                    dimmed = true
                end
                for _, d in ipairs(Engine.DIFFICULTIES) do
                    if btn.label == d.label then dimmed = true break end
                end
            end
            if not dimmed then
                btn.action()
            end
        end
    end
end

function MenuScreen.pollStart()
    if state._start then
        state._start = false
        return {
            mode        = state.mode,
            engineKey   = state.engineKey,
            diffIndex   = state.diffIndex,
            playerColor = state.playerColor,
        }
    end
    return nil
end

return MenuScreen
