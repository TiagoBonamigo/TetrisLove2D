local Constants = require("src.constants")

local Scoring = {}
Scoring.__index = Scoring

function Scoring.new(startLevel)
    local self = setmetatable({}, Scoring)
    self.score = 0
    self.lines = 0
    self.level = startLevel or 0
    self.startLevel = startLevel or 0

    -- Piece statistics
    self.stats = {}
    for i = 1, 7 do
        self.stats[i] = 0
    end

    return self
end

function Scoring:addLineClear(numLines)
    if numLines <= 0 then return end

    local base = Constants.LINE_SCORES[numLines]
    if base then
        self.score = self.score + base * (self.level + 1)
    end

    self.lines = self.lines + numLines
    self:updateLevel()
end

function Scoring:addSoftDrop(cells)
    self.score = self.score + cells * Constants.SOFT_DROP_SCORE
end

function Scoring:addPieceStat(pieceType)
    self.stats[pieceType] = self.stats[pieceType] + 1
end

function Scoring:updateLevel()
    -- NES level-up logic:
    -- For starting levels 0-9, first level-up at (startLevel+1)*10 lines
    -- After that, every 10 lines
    local targetLines
    if self.startLevel <= 9 then
        targetLines = (self.startLevel + 1) * 10
    else
        targetLines = math.max(100, self.startLevel * 10 - 50)
    end

    if self.lines >= targetLines then
        local extraLines = self.lines - targetLines
        self.level = self.startLevel + 1 + math.floor(extraLines / 10)
    end
end

function Scoring:getGravity()
    return Constants.getGravity(self.level)
end

return Scoring
