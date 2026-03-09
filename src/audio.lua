local Audio = {}
Audio.__index = Audio

function Audio.new()
    local self = setmetatable({}, Audio)
    self.sounds = {}
    self.music = nil

    -- Try to load sounds (with nil guards for missing files)
    local soundFiles = {
        move = "assets/sounds/move",
        rotate = "assets/sounds/rotate",
        drop = "assets/sounds/drop",
        lineclear = "assets/sounds/lineclear",
        tetris = "assets/sounds/tetris",
        levelup = "assets/sounds/levelup",
        gameover = "assets/sounds/gameover",
    }

    local extensions = {".wav", ".ogg", ".mp3"}

    for name, path in pairs(soundFiles) do
        for _, ext in ipairs(extensions) do
            local fullPath = path .. ext
            local info = love.filesystem.getInfo(fullPath)
            if info then
                local ok, source = pcall(love.audio.newSource, fullPath, "static")
                if ok then
                    self.sounds[name] = source
                    break
                end
            end
        end
    end

    -- Try to load music
    local musicFiles = {"assets/music/theme.ogg", "assets/music/theme.mp3", "assets/music/theme.wav"}
    for _, path in ipairs(musicFiles) do
        local info = love.filesystem.getInfo(path)
        if info then
            local ok, source = pcall(love.audio.newSource, path, "stream")
            if ok then
                self.music = source
                self.music:setLooping(true)
                break
            end
        end
    end

    return self
end

function Audio:play(name)
    local sound = self.sounds[name]
    if sound then
        sound:stop()
        sound:play()
    end
end

function Audio:playMusic()
    if self.music then
        self.music:play()
    end
end

function Audio:stopMusic()
    if self.music then
        self.music:stop()
    end
end

function Audio:pauseMusic()
    if self.music then
        self.music:pause()
    end
end

function Audio:resumeMusic()
    if self.music then
        self.music:play()
    end
end

return Audio
