local Constants = require("src.constants")
local Board = require("src.board")
local Piece = require("src.piece")
local Input = require("src.input")
local Scoring = require("src.scoring")
local Animation = require("src.animation")

local Game = {}
Game.__index = Game

function Game.new(startLevel)
    local self = setmetatable({}, Game)

    self.board = Board.new()
    self.input = Input.new()
    self.scoring = Scoring.new(startLevel)
    self.random = Piece.RandomGenerator.new()

    -- Frame accumulator for NES-accurate timing
    self.frameAccum = 0
    self.frameDuration = 1.0 / Constants.NES_FPS

    -- Gravity
    self.gravityCounter = 0

    -- Current and next piece
    self.nextPieceType = self.random:next()
    self:spawnPiece()

    -- Game state
    self.gameOver = false
    self.paused = false

    -- Animation state
    self.lineClearAnim = nil
    self.pendingClearLines = nil

    -- Soft drop tracking
    self.softDropping = false

    return self
end

function Game:spawnPiece()
    self.currentPiece = Piece.new(self.nextPieceType)
    self.nextPieceType = self.random:next()
    self.gravityCounter = 0
    self.softDropping = false

    -- Track piece stats
    self.scoring:addPieceStat(self.currentPiece.type)

    -- Check for game over
    local blocks = self.currentPiece:getBlocks()
    if self.board:checkCollision(blocks) then
        self.gameOver = true
    end
end

function Game:update(dt)
    if self.gameOver or self.paused then return end

    -- Accumulate time and tick at NES frame rate
    self.frameAccum = self.frameAccum + dt
    while self.frameAccum >= self.frameDuration do
        self.frameAccum = self.frameAccum - self.frameDuration
        self:tick()
    end
end

function Game:tick()
    if self.gameOver then return end

    -- Handle line clear animation
    if self.lineClearAnim then
        Animation.updateLineClear(self.lineClearAnim)
        if self.lineClearAnim.done then
            -- Actually clear the lines
            self.board:clearLines(self.pendingClearLines)
            self.scoring:addLineClear(#self.pendingClearLines)
            self.lineClearAnim = nil
            self.pendingClearLines = nil
            -- Spawn next piece
            self:spawnPiece()
        end
        return  -- Don't process input during line clear
    end

    -- Update input
    self.input:update()

    -- Handle rotation (edge-triggered)
    if self.input:justPressed("rotateCW") then
        self:tryRotate(1)
    end
    if self.input:justPressed("rotateCCW") then
        self:tryRotate(-1)
    end

    -- Handle horizontal movement (DAS)
    local hMove = self.input:getHorizontalMove()
    if hMove ~= 0 then
        self:tryMove(0, hMove)
    end

    -- Handle soft drop
    local softDrop = self.input:isDown("down")
    if softDrop then
        self.gravityCounter = self.gravityCounter + 1
        local dropSpeed = 2  -- soft drop = every 2 frames
        if self.gravityCounter >= dropSpeed then
            self.gravityCounter = 0
            if self:tryMove(1, 0) then
                self.scoring:addSoftDrop(1)
            else
                -- Can't move down, lock immediately
                self:lockAndCheck()
            end
        end
    else
        -- Normal gravity
        self.gravityCounter = self.gravityCounter + 1
        local gravity = self.scoring:getGravity()
        if self.gravityCounter >= gravity then
            self.gravityCounter = 0
            if not self:tryMove(1, 0) then
                -- Can't move down, lock immediately (no lock delay in NES)
                self:lockAndCheck()
            end
        end
    end
end

function Game:tryMove(drow, dcol)
    local p = self.currentPiece
    local blocks = p:getBlocksAt(p.row + drow, p.col + dcol, p.rotation)
    if not self.board:checkCollision(blocks) then
        p:move(drow, dcol)
        return true
    end
    return false
end

function Game:tryRotate(direction)
    local p = self.currentPiece
    local newRot = p:getNextRotation(direction)
    local blocks = p:getBlocksAt(p.row, p.col, newRot)
    -- NRS: no wall kicks, just fail silently
    if not self.board:checkCollision(blocks) then
        p:setRotation(newRot)
        return true
    end
    return false
end

function Game:lockAndCheck()
    self.board:lockPiece(self.currentPiece)
    self.currentPiece = nil

    -- Check for line clears
    local fullLines = self.board:findFullLines()
    if #fullLines > 0 then
        -- Start line clear animation
        self.lineClearAnim = Animation.newLineClear(fullLines)
        self.pendingClearLines = fullLines
    else
        -- No lines, spawn next piece immediately
        self:spawnPiece()
    end
end

-- Get lines that should be flashing (for renderer)
function Game:getFlashLines()
    if self.lineClearAnim and Animation.isFlashing(self.lineClearAnim) then
        return self.pendingClearLines
    end
    return {}
end

return Game
