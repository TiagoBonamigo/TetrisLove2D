local Constants = require("src.constants")

local Title = {}
Title.__index = Title

function Title.new(stateManager, renderer, audio)
    local self = setmetatable({}, Title)
    self.stateManager = stateManager
    self.renderer = renderer
    self.audio = audio
    self.selectedLevel = 0
    self.blinkTimer = 0
    self.blinkOn = true
    return self
end

function Title:enter()
end

function Title:update(dt)
    self.blinkTimer = self.blinkTimer + dt
    if self.blinkTimer >= 0.5 then
        self.blinkTimer = self.blinkTimer - 0.5
        self.blinkOn = not self.blinkOn
    end
end

function Title:draw()
    self.renderer:beginDraw()
    self.renderer:drawTitleScreen(self.selectedLevel, self.blinkOn)
    self.renderer:endDraw()
end

function Title:keypressed(key)
    if key == "left" then
        self.selectedLevel = (self.selectedLevel - 1) % 20
    elseif key == "right" then
        self.selectedLevel = (self.selectedLevel + 1) % 20
    elseif key == "up" then
        self.selectedLevel = (self.selectedLevel - 10) % 20
    elseif key == "down" then
        self.selectedLevel = (self.selectedLevel + 10) % 20
    elseif key == "return" then
        local Playing = require("src.states.playing")
        local playState = Playing.new(self.stateManager, self.renderer, self.audio, self.selectedLevel)
        self.stateManager:switch(playState)
    end
end

return Title
