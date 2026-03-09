local StateManager = require("src.states.statemanager")
local Renderer = require("src.renderer")
local Audio = require("src.audio")
local Title = require("src.states.title")

local stateManager
local renderer
local audio

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")

    renderer = Renderer.new()
    audio = Audio.new()
    stateManager = StateManager.new()

    local titleState = Title.new(stateManager, renderer, audio)
    stateManager:push(titleState)
end

function love.update(dt)
    stateManager:update(dt)
end

function love.draw()
    stateManager:draw()
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
        return
    end
    stateManager:keypressed(key)
end

function love.keyreleased(key)
    stateManager:keyreleased(key)
end

function love.focus(focused)
    stateManager:focus(focused)
end
