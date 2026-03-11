math.randomseed(os.time())

local cmds    = love.thread.getChannel("engine_cmds")
local results = love.thread.getChannel("engine_results")

while true do
    local cmd = cmds:demand()

    if cmd.type == "quit" then
        break

    elseif cmd.type == "getmove" then
        local fen        = cmd.fen
        local enginePath = cmd.enginePath
        local movetime   = cmd.movetime   or 1000
        local skillLevel = cmd.skillLevel

        local uid      = os.time() .. "_" .. math.random(100000)
        local cmdFile  = "/tmp/chess_cmd_"  .. uid .. ".txt"
        local outFile  = "/tmp/chess_out_"  .. uid .. ".txt"

        local f = io.open(cmdFile, "w")
        if f then
            f:write("uci\n")
            f:write("ucinewgame\n")
            if skillLevel then
                f:write("setoption name Skill Level value " .. tostring(skillLevel) .. "\n")
                f:write("setoption name UCI_LimitStrength value true\n")
            end
            f:write("position fen " .. fen .. "\n")
            f:write("go movetime " .. tostring(movetime) .. "\n")
            f:close()
        end

        local sleepSec = math.ceil(movetime / 1000) + 2
        local shellCmd = string.format(
            "(cat '%s'; sleep %d) | '%s' > '%s' 2>/dev/null",
            cmdFile, sleepSec, enginePath, outFile
        )
        os.execute(shellCmd)

        local move = nil
        local outF = io.open(outFile, "r")
        if outF then
            local output = outF:read("*a")
            outF:close()
            move = output:match("bestmove (%a%d%a%d%a?)")
            if move == "(none)" then move = nil end
        end

        os.remove(cmdFile)
        os.remove(outFile)

        results:push({ move = move })
    end
end
