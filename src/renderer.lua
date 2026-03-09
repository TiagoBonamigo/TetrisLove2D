local Constants = require("src.constants")

local Renderer = {}
Renderer.__index = Renderer

function Renderer.new()
    local self = setmetatable({}, Renderer)
    -- Create a canvas at NES resolution for pixel-perfect scaling
    self.canvas = love.graphics.newCanvas(Constants.LOGICAL_W, Constants.LOGICAL_H)
    self.canvas:setFilter("nearest", "nearest")

    -- Try to load pixel font
    local ok, font = pcall(function()
        return love.graphics.newFont("assets/fonts/PressStart2P.ttf", 8)
    end)
    if ok then
        self.font = font
    else
        -- Fallback: use default font at small size
        self.font = love.graphics.newFont(8)
    end

    return self
end

function Renderer:beginDraw()
    love.graphics.setCanvas(self.canvas)
    love.graphics.clear(0, 0, 0, 1)
    love.graphics.setFont(self.font)
end

function Renderer:endDraw()
    love.graphics.setCanvas()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.canvas, 0, 0, 0, Constants.SCALE, Constants.SCALE)
end

-- Draw a single NES-style beveled block
function Renderer:drawBlock(x, y, color, size)
    size = size or Constants.CELL_SIZE
    local r, g, b = color[1] / 255, color[2] / 255, color[3] / 255

    -- Main block color
    love.graphics.setColor(r, g, b, 1)
    love.graphics.rectangle("fill", x, y, size, size)

    -- Light edge (top-left) - brighter
    local lr = math.min(r + 0.35, 1)
    local lg = math.min(g + 0.35, 1)
    local lb = math.min(b + 0.35, 1)
    love.graphics.setColor(lr, lg, lb, 1)
    love.graphics.rectangle("fill", x, y, size, 1)      -- top
    love.graphics.rectangle("fill", x, y, 1, size)      -- left

    -- Dark edge (bottom-right) - darker
    local dr = math.max(r - 0.3, 0)
    local dg = math.max(g - 0.3, 0)
    local db = math.max(b - 0.3, 0)
    love.graphics.setColor(dr, dg, db, 1)
    love.graphics.rectangle("fill", x, y + size - 1, size, 1)  -- bottom
    love.graphics.rectangle("fill", x + size - 1, y, 1, size)  -- right

    -- Inner highlight pixel
    love.graphics.setColor(lr, lg, lb, 0.5)
    love.graphics.rectangle("fill", x + 1, y + 1, 1, 1)
end

-- Draw a gray block (for game over curtain)
function Renderer:drawGrayBlock(x, y, size)
    size = size or Constants.CELL_SIZE
    love.graphics.setColor(0.45, 0.45, 0.45, 1)
    love.graphics.rectangle("fill", x, y, size, size)
    love.graphics.setColor(0.6, 0.6, 0.6, 1)
    love.graphics.rectangle("fill", x, y, size, 1)
    love.graphics.rectangle("fill", x, y, 1, size)
    love.graphics.setColor(0.25, 0.25, 0.25, 1)
    love.graphics.rectangle("fill", x, y + size - 1, size, 1)
    love.graphics.rectangle("fill", x + size - 1, y, 1, size)
end

-- Draw the playfield border
function Renderer:drawPlayfield()
    local fx = Constants.FIELD_X
    local fy = Constants.FIELD_Y
    local fw = Constants.GRID_COLS * Constants.CELL_SIZE
    local fh = Constants.GRID_ROWS * Constants.CELL_SIZE

    -- Dark background for playfield
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", fx, fy, fw, fh)

    -- Border
    love.graphics.setColor(0.6, 0.6, 0.6, 1)
    love.graphics.rectangle("line", fx - 1, fy - 1, fw + 2, fh + 2)
end

-- Draw locked blocks on the board
function Renderer:drawBoard(board, level, flashLines)
    flashLines = flashLines or {}

    local fx = Constants.FIELD_X
    local fy = Constants.FIELD_Y
    local cs = Constants.CELL_SIZE

    for r = 0, Constants.GRID_ROWS - 1 do
        -- Check if this row is flashing
        local isFlashing = false
        for _, fl in ipairs(flashLines) do
            if fl == r then
                isFlashing = true
                break
            end
        end

        for c = 0, Constants.GRID_COLS - 1 do
            local cell = board.grid[r][c]
            if cell ~= 0 then
                local x = fx + c * cs
                local y = fy + r * cs

                if isFlashing then
                    -- Flash white during line clear animation
                    self:drawBlock(x, y, {255, 255, 255})
                elseif cell == -1 then
                    -- Gray curtain block
                    self:drawGrayBlock(x, y)
                else
                    local color = Constants.getPieceColor(cell, level)
                    self:drawBlock(x, y, color)
                end
            end
        end
    end
end

-- Draw the active falling piece
function Renderer:drawPiece(piece, level)
    if not piece then return end

    local fx = Constants.FIELD_X
    local fy = Constants.FIELD_Y
    local cs = Constants.CELL_SIZE
    local color = Constants.getPieceColor(piece.type, level)
    local blocks = piece:getBlocks()

    for _, b in ipairs(blocks) do
        if b.row >= 0 then
            local x = fx + b.col * cs
            local y = fy + b.row * cs
            self:drawBlock(x, y, color)
        end
    end
end

-- Draw next piece preview
function Renderer:drawNextPiece(pieceType, level)
    if not pieceType then return end

    local Piece = require("src.piece")
    local nx = Constants.NEXT_X
    local ny = Constants.NEXT_Y
    local cs = Constants.CELL_SIZE
    local color = Constants.getPieceColor(pieceType, level)

    -- "NEXT" label
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("NEXT", nx, ny - 12)

    -- Draw the piece in its default rotation
    local data = Piece.PIECE_DATA[pieceType][1]
    for _, offset in ipairs(data) do
        local x = nx + offset[2] * cs
        local y = ny + offset[1] * cs
        self:drawBlock(x, y, color)
    end
end

-- Draw score, level, lines UI
function Renderer:drawHUD(scoring)
    love.graphics.setColor(1, 1, 1, 1)

    -- Score
    love.graphics.print("SCORE", Constants.SCORE_X, Constants.SCORE_Y)
    love.graphics.print(string.format("%07d", scoring.score), Constants.SCORE_X, Constants.SCORE_Y + 10)

    -- Lines
    love.graphics.print("LINES-" .. string.format("%03d", scoring.lines), Constants.LINES_X, Constants.LINES_Y)

    -- Level
    love.graphics.print("LEVEL", Constants.LEVEL_X, Constants.LEVEL_Y)
    love.graphics.print(string.format("%02d", scoring.level), Constants.LEVEL_X + 8, Constants.LEVEL_Y + 10)
end

-- Draw piece statistics
function Renderer:drawStats(stats, level)
    local sx = Constants.STATS_X
    local sy = Constants.STATS_Y
    local cs = Constants.CELL_SIZE

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("STATISTICS", sx, sy - 16)

    local Piece = require("src.piece")

    for i = 1, 7 do
        local y = sy + (i - 1) * 16
        local color = Constants.getPieceColor(i, level)

        -- Draw mini piece
        local data = Piece.PIECE_DATA[i][1]
        for _, offset in ipairs(data) do
            local bx = sx + offset[2] * (cs - 2)
            local by = y + offset[1] * (cs - 2)
            self:drawBlock(bx, by, color, cs - 2)
        end

        -- Draw count
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print(string.format("%03d", stats[i]), sx + 32, y + 2)
    end
end

-- Draw title screen
function Renderer:drawTitleScreen(selectedLevel, blinkOn)
    love.graphics.setColor(1, 1, 1, 1)

    -- Title
    love.graphics.print("TETRIS", 100, 40)

    -- Level select
    love.graphics.print("LEVEL SELECT", 80, 100)

    -- Level grid (0-19, 2 rows of 10)
    for i = 0, 19 do
        local col = i % 10
        local row = math.floor(i / 10)
        local x = 64 + col * 14
        local y = 120 + row * 14

        if i == selectedLevel then
            love.graphics.setColor(1, 0.3, 0.3, 1)
            love.graphics.rectangle("fill", x - 1, y - 1, 13, 13)
        end

        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print(string.format("%X", i), x + 2, y + 2)
    end

    -- Push start blink
    if blinkOn then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print("PUSH START", 88, 180)
    end

    -- Controls
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.print("LEFT/RIGHT: SELECT", 56, 210)
    love.graphics.print("ENTER: START", 80, 222)
end

-- Draw pause overlay
function Renderer:drawPauseOverlay()
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, 0, Constants.LOGICAL_W, Constants.LOGICAL_H)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("PAUSED", 104, 112)
    love.graphics.print("PRESS ENTER", 88, 132)
end

-- Draw game over text
function Renderer:drawGameOverText(score)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("GAME OVER", 92, 100)
    love.graphics.print("SCORE: " .. string.format("%07d", score), 72, 120)
    love.graphics.print("PRESS ENTER", 80, 150)
end

return Renderer
