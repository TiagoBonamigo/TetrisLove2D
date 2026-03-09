local Constants = require("src.constants")

local Piece = {}
Piece.__index = Piece

-- All 7 tetrominoes with NRS rotation states
-- Each rotation state is a list of {row, col} offsets from the piece origin
-- NRS = Nintendo Rotation System (no wall kicks)
local PIECE_DATA = {
    -- T-piece
    [Constants.T_PIECE] = {
        { {0,0}, {0,1}, {0,2}, {1,1} },
        { {0,0}, {1,0}, {2,0}, {1,1} },
        { {1,0}, {1,1}, {1,2}, {0,1} },
        { {0,1}, {1,1}, {2,1}, {1,0} },
    },
    -- J-piece
    [Constants.J_PIECE] = {
        { {0,0}, {1,0}, {1,1}, {1,2} },
        { {0,0}, {0,1}, {1,0}, {2,0} },
        { {0,0}, {0,1}, {0,2}, {1,2} },
        { {0,1}, {1,1}, {2,0}, {2,1} },
    },
    -- Z-piece
    [Constants.Z_PIECE] = {
        { {0,0}, {0,1}, {1,1}, {1,2} },
        { {0,1}, {1,0}, {1,1}, {2,0} },
        { {0,0}, {0,1}, {1,1}, {1,2} },
        { {0,1}, {1,0}, {1,1}, {2,0} },
    },
    -- O-piece
    [Constants.O_PIECE] = {
        { {0,0}, {0,1}, {1,0}, {1,1} },
        { {0,0}, {0,1}, {1,0}, {1,1} },
        { {0,0}, {0,1}, {1,0}, {1,1} },
        { {0,0}, {0,1}, {1,0}, {1,1} },
    },
    -- S-piece
    [Constants.S_PIECE] = {
        { {0,1}, {0,2}, {1,0}, {1,1} },
        { {0,0}, {1,0}, {1,1}, {2,1} },
        { {0,1}, {0,2}, {1,0}, {1,1} },
        { {0,0}, {1,0}, {1,1}, {2,1} },
    },
    -- L-piece
    [Constants.L_PIECE] = {
        { {0,2}, {1,0}, {1,1}, {1,2} },
        { {0,0}, {1,0}, {2,0}, {2,1} },
        { {0,0}, {0,1}, {0,2}, {1,0} },
        { {0,0}, {0,1}, {1,1}, {2,1} },
    },
    -- I-piece
    [Constants.I_PIECE] = {
        { {0,0}, {0,1}, {0,2}, {0,3} },
        { {0,0}, {1,0}, {2,0}, {3,0} },
        { {0,0}, {0,1}, {0,2}, {0,3} },
        { {0,0}, {1,0}, {2,0}, {3,0} },
    },
}

-- Spawn column offsets for each piece type (NES positions)
local SPAWN_COL = {
    [Constants.T_PIECE] = 3,
    [Constants.J_PIECE] = 3,
    [Constants.Z_PIECE] = 3,
    [Constants.O_PIECE] = 4,
    [Constants.S_PIECE] = 3,
    [Constants.L_PIECE] = 3,
    [Constants.I_PIECE] = 3,
}

function Piece.new(pieceType)
    local self = setmetatable({}, Piece)
    self.type = pieceType
    self.rotation = 1  -- 1-4
    self.row = 0        -- 0-indexed from top
    self.col = SPAWN_COL[pieceType]
    return self
end

function Piece:getBlocks()
    local data = PIECE_DATA[self.type][self.rotation]
    local blocks = {}
    for i, offset in ipairs(data) do
        blocks[i] = { row = self.row + offset[1], col = self.col + offset[2] }
    end
    return blocks
end

function Piece:getBlocksAt(row, col, rotation)
    local data = PIECE_DATA[self.type][rotation]
    local blocks = {}
    for i, offset in ipairs(data) do
        blocks[i] = { row = row + offset[1], col = col + offset[2] }
    end
    return blocks
end

function Piece:move(drow, dcol)
    self.row = self.row + drow
    self.col = self.col + dcol
end

function Piece:getNextRotation(direction)
    -- direction: 1 = clockwise, -1 = counter-clockwise
    local r = self.rotation + direction
    if r < 1 then r = 4 end
    if r > 4 then r = 1 end
    return r
end

function Piece:setRotation(r)
    self.rotation = r
end

-- NES random piece generator
local RandomGenerator = {}
RandomGenerator.__index = RandomGenerator

function RandomGenerator.new()
    local self = setmetatable({}, RandomGenerator)
    self.lastPiece = 0
    return self
end

function RandomGenerator:next()
    -- Roll 1-8 (8 slots, slot 8 = dummy that forces reroll)
    local roll = love.math.random(1, 8)

    -- If roll == 8 (dummy) or same as last piece, reroll once
    if roll == 8 or roll == self.lastPiece then
        roll = love.math.random(1, 7)
    end

    self.lastPiece = roll
    return roll
end

Piece.RandomGenerator = RandomGenerator
Piece.PIECE_DATA = PIECE_DATA

return Piece
