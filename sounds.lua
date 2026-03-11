local Sounds = {}

Sounds.sounds = {}
Sounds.enabled = true
Sounds.volume = 0.5

function Sounds.initialize()
    Sounds.loadSound("capture", "assets/sounds/capture.mp3")
    Sounds.loadSound("castle", "assets/sounds/castle.mp3")
    Sounds.loadSound("move-check", "assets/sounds/move-check.mp3")
    Sounds.loadSound("move-self", "assets/sounds/move-self.mp3")
    Sounds.loadSound("promote", "assets/sounds/promote.mp3")
end

function Sounds.loadSound(name, path)
    if love.filesystem.getInfo(path) then
        Sounds.sounds[name] = love.audio.newSource(path, "static")
        Sounds.sounds[name]:setVolume(Sounds.volume)
    else
        print("Warning: Sound file not found: " .. path)
    end
end

function Sounds.play(soundName)
    if not Sounds.enabled then return end
    
    local sound = Sounds.sounds[soundName]
    if sound then
        sound:stop()
        sound:play()
    end
end

function Sounds.playMove(isCapture, isCheck)
    if isCapture then
        Sounds.play("capture")
    elseif isCheck then
        Sounds.play("move-check")
    else
        Sounds.play("move-self")
    end
end

function Sounds.setVolume(volume)
    Sounds.volume = math.max(0, math.min(1, volume))
    for _, sound in pairs(Sounds.sounds) do
        sound:setVolume(Sounds.volume)
    end
end

function Sounds.toggle()
    Sounds.enabled = not Sounds.enabled
    return Sounds.enabled
end

return Sounds