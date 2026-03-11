local Engine = {}

local ENGINES = {
    stockfish = {
        name       = "Stockfish",
        path       = "/nix/store/l4y0zjkvmnbqwz8grmb34d280n599i75-stockfish-17/bin/stockfish",
        hasSkill   = true,
    },
}

local DIFFICULTIES = {
    { label = "Easy",    skillLevel = 1,  movetime = 200  },
    { label = "Medium",  skillLevel = 10, movetime = 1000 },
    { label = "Hard",    skillLevel = 18, movetime = 2000 },
    { label = "Max",     skillLevel = 20, movetime = 5000 },
}

Engine.ENGINES      = ENGINES
Engine.DIFFICULTIES = DIFFICULTIES

local thread     = nil
local cmds       = nil
local results    = nil
local thinking   = false

function Engine.start()
    cmds    = love.thread.getChannel("engine_cmds")
    results = love.thread.getChannel("engine_results")
    thread  = love.thread.newThread("engine_thread.lua")
    thread:start()
    thinking = false
end

function Engine.stop()
    if cmds then
        cmds:push({ type = "quit" })
    end
    thread  = nil
    cmds    = nil
    results = nil
    thinking = false
end

function Engine.requestMove(engineKey, difficultyIndex, fen)
    if thinking then return end
    local eng  = ENGINES[engineKey]
    local diff = DIFFICULTIES[difficultyIndex]
    if not eng or not diff then return end

    cmds:push({
        type        = "getmove",
        fen         = fen,
        enginePath  = eng.path,
        movetime    = diff.movetime,
        skillLevel  = eng.hasSkill and diff.skillLevel or nil,
    })
    thinking = true
end

function Engine.pollMove()
    if not results then return nil end
    local r = results:pop()
    if r then
        thinking = false
        return r.move
    end
    return nil
end

function Engine.isThinking()
    return thinking
end

return Engine
