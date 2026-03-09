local Constants = require("src.constants")

local Board = {}
Board.__index = Board

function Board.new()
    local self = setmetatable({}, Board)
    self.grid = {}
    for r = 0, Constants.GRID_ROWS - 1 do
        self.grid[r] = {}
        for c = 0, Constants.GRID_COLS - 1 do
            self.grid[r][c] = 0  -- 0 = empty, 1-7 = piece type
        end
    end
    return self
end

function Board:getCell(row, col)
    if row < 0 or row >= Constants.GRID_ROWS or col < 0 or col >= Constants.GRID_COLS then
        return -1  -- out of bounds
    end
    return self.grid[row][col]
end

function Board:checkCollision(blocks)
    for _, b in ipairs(blocks) do
        if b.col < 0 or b.col >= Constants.GRID_COLS then
            return true
        end
        if b.row >= Constants.GRID_ROWS then
            return true
        end
        -- Allow blocks above the field (row < 0)
        if b.row >= 0 and self.grid[b.row][b.col] ~= 0 then
            return true
        end
    end
    return false
end

function Board:lockPiece(piece)
    local blocks = piece:getBlocks()
    for _, b in ipairs(blocks) do
        if b.row >= 0 and b.row < Constants.GRID_ROWS then
            self.grid[b.row][b.col] = piece.type
        end
    end
end

function Board:findFullLines()
    local fullLines = {}
    for r = 0, Constants.GRID_ROWS - 1 do
        local full = true
        for c = 0, Constants.GRID_COLS - 1 do
            if self.grid[r][c] == 0 then
                full = false
                break
            end
        end
        if full then
            fullLines[#fullLines + 1] = r
        end
    end
    return fullLines
end

function Board:clearLines(lines)
    -- Sort descending so we remove from bottom up
    table.sort(lines, function(a, b) return a > b end)

    for _, line in ipairs(lines) do
        -- Shift everything above down by one
        for r = line, 1, -1 do
            for c = 0, Constants.GRID_COLS - 1 do
                self.grid[r][c] = self.grid[r - 1][c]
            end
        end
        -- Clear top row
        for c = 0, Constants.GRID_COLS - 1 do
            self.grid[0][c] = 0
        end
    end
end

-- Check if piece spawn position is blocked (game over condition)
function Board:isTopBlocked(blocks)
    for _, b in ipairs(blocks) do
        if b.row >= 0 and b.row < Constants.GRID_ROWS then
            if self.grid[b.row][b.col] ~= 0 then
                return true
            end
        end
    end
    return false
end

-- Fill row with gray blocks (for game over curtain)
function Board:fillRow(row)
    for c = 0, Constants.GRID_COLS - 1 do
        self.grid[row][c] = -1  -- -1 = gray/curtain block
    end
end

return Board
