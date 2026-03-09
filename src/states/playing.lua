local Game = require("src.game")
local Animation = require("src.animation")

local Playing = {}
Playing.__index = Playing

function Playing.new(stateManager, renderer, audio, startLevel)
    local self = setmetatable({}, Playing)
    self.stateManager = stateManager
    self.renderer = renderer
    self.audio = audio
    self.game = Game.new(startLevel)
    self.curtainAnim = nil
    self.showGameOverText = false
    self.prevLevel = startLevel
    self.prevLineCount = 0
    return self
end

function Playing:enter()
    self.audio:playMusic()
end

function Playing:exit()
    self.audio:stopMusic()
end

function Playing:pause()
    self.audio:pauseMusic()
end

function Playing:resume()
    if not self.game.paused then
        self.audio:resumeMusic()
    end
end

function Playing:update(dt)
    if self.showGameOverText then
        return
    end

    -- Game over curtain animation
    if self.curtainAnim then
        -- Tick curtain at NES rate
        self.game.frameAccum = self.game.frameAccum + dt
        while self.game.frameAccum >= self.game.frameDuration do
            self.game.frameAccum = self.game.frameAccum - self.game.frameDuration
            Animation.updateCurtain(self.curtainAnim, self.game.board)
            if self.curtainAnim.done then
                self.showGameOverText = true
                self.curtainAnim = nil
                break
            end
        end
        return
    end

    if self.game.paused then return end

    -- Check for game over transition
    if self.game.gameOver and not self.curtainAnim then
        self.audio:stopMusic()
        self.audio:play("gameover")
        self.curtainAnim = Animation.newCurtain()
        return
    end

    -- Track level/line changes for audio cues
    local prevLines = self.prevLineCount

    self.game:update(dt)

    -- Audio triggers
    local newLines = self.game.scoring.lines
    if newLines > prevLines then
        local cleared = newLines - prevLines
        if cleared >= 4 then
            self.audio:play("tetris")
        else
            self.audio:play("lineclear")
        end
    end

    if self.game.scoring.level > self.prevLevel then
        self.audio:play("levelup")
        self.prevLevel = self.game.scoring.level
    end

    self.prevLineCount = self.game.scoring.lines
end

function Playing:draw()
    local g = self.game
    self.renderer:beginDraw()

    self.renderer:drawPlayfield()
    self.renderer:drawBoard(g.board, g.scoring.level, g:getFlashLines())

    if g.currentPiece and not self.curtainAnim then
        self.renderer:drawPiece(g.currentPiece, g.scoring.level)
    end

    self.renderer:drawNextPiece(g.nextPieceType, g.scoring.level)
    self.renderer:drawHUD(g.scoring)
    self.renderer:drawStats(g.scoring.stats, g.scoring.level)

    if self.showGameOverText then
        self.renderer:drawGameOverText(g.scoring.score)
    end

    if g.paused then
        self.renderer:drawPauseOverlay()
    end

    self.renderer:endDraw()
end

function Playing:keypressed(key)
    if self.showGameOverText then
        if key == "return" then
            -- Go back to title
            local Title = require("src.states.title")
            local titleState = Title.new(self.stateManager, self.renderer, self.audio)
            self.stateManager:switch(titleState)
        end
        return
    end

    if self.curtainAnim then return end

    if key == "return" then
        self.game.paused = not self.game.paused
        if self.game.paused then
            self.audio:pauseMusic()
        else
            self.audio:resumeMusic()
        end
    end

    -- Audio for move/rotate (handled here for immediate feedback)
    if not self.game.paused and not self.game.gameOver then
        if key == "left" or key == "right" then
            self.audio:play("move")
        elseif key == "z" or key == "x" or key == "up" then
            self.audio:play("rotate")
        end
    end
end

function Playing:focus(focused)
    -- Auto-pause on focus loss
    if not focused and not self.game.paused and not self.game.gameOver then
        self.game.paused = true
        self.audio:pauseMusic()
    end
end

return Playing
