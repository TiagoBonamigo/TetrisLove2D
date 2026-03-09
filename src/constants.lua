local Constants = {}

-- NES NTSC frame rate
Constants.NES_FPS = 60.0988

-- Grid dimensions
Constants.GRID_COLS = 10
Constants.GRID_ROWS = 20
Constants.CELL_SIZE = 8  -- logical pixels

-- Scale factor (768/256 = 3, 720/240 = 3)
Constants.SCALE = 3
Constants.LOGICAL_W = 256
Constants.LOGICAL_H = 240

-- Playfield position (logical coords)
Constants.FIELD_X = 96
Constants.FIELD_Y = 40

-- DAS (Delayed Auto Shift)
Constants.DAS_INITIAL = 16  -- frames
Constants.DAS_REPEAT = 6    -- frames

-- NES NTSC gravity table (frames per drop, indexed by level)
Constants.GRAVITY = {
    [0]  = 48, [1]  = 43, [2]  = 38, [3]  = 33, [4]  = 28,
    [5]  = 23, [6]  = 18, [7]  = 13, [8]  = 8,  [9]  = 6,
    [10] = 5,  [11] = 5,  [12] = 5,  [13] = 4,  [14] = 4,
    [15] = 4,  [16] = 3,  [17] = 3,  [18] = 3,
    [19] = 2,  [20] = 2,  [21] = 2,  [22] = 2,  [23] = 2,
    [24] = 2,  [25] = 2,  [26] = 2,  [27] = 2,  [28] = 2,
    [29] = 1,
}

-- Get gravity for any level (clamp at 29+)
function Constants.getGravity(level)
    if level >= 29 then return 1 end
    return Constants.GRAVITY[level] or 1
end

-- Scoring: lines cleared -> base points
Constants.LINE_SCORES = {
    [1] = 40,
    [2] = 100,
    [3] = 300,
    [4] = 1200,
}

-- Soft drop: 1 point per cell
Constants.SOFT_DROP_SCORE = 1

-- Lines per level
Constants.LINES_PER_LEVEL = 10

-- Piece types
Constants.T_PIECE = 1
Constants.J_PIECE = 2
Constants.Z_PIECE = 3
Constants.O_PIECE = 4
Constants.S_PIECE = 5
Constants.L_PIECE = 6
Constants.I_PIECE = 7

Constants.PIECE_NAMES = { "T", "J", "Z", "O", "S", "L", "I" }

-- NES color palettes (10 palettes, cycling every 10 levels)
-- Each palette has 3 colors used by pieces: color1, color2, color3
-- Piece-to-color mapping (which of the 3 colors each piece uses):
--   T=1, J=2, Z=1, O=1, S=2, L=2, I=3 (approximation of NES mapping)
Constants.PIECE_COLOR_INDEX = {
    [1] = 1,  -- T -> color1
    [2] = 2,  -- J -> color2
    [3] = 1,  -- Z -> color1
    [4] = 1,  -- O -> color1
    [5] = 2,  -- S -> color2
    [6] = 2,  -- L -> color2
    [7] = 3,  -- I -> color3
}

-- 10 NES-style palettes {color1, color2, color3}
-- Each color is {r, g, b} in 0-255 range
Constants.PALETTES = {
    [0] = { -- Level 0: Blue/Cyan
        {0, 88, 248},    -- blue
        {60, 188, 252},  -- cyan
        {255, 255, 255}, -- white
    },
    [1] = { -- Level 1: Green
        {0, 168, 0},     -- green
        {128, 208, 16},  -- lime
        {255, 255, 255}, -- white
    },
    [2] = { -- Level 2: Purple
        {152, 0, 168},   -- purple
        {248, 56, 248},  -- magenta
        {255, 255, 255}, -- white
    },
    [3] = { -- Level 3: Blue/Green
        {0, 88, 248},    -- blue
        {0, 168, 68},    -- green
        {255, 255, 255}, -- white
    },
    [4] = { -- Level 4: Red/Cyan
        {216, 0, 48},    -- red
        {0, 232, 216},   -- teal
        {255, 255, 255}, -- white
    },
    [5] = { -- Level 5: Cyan/Gray
        {0, 232, 216},   -- teal
        {104, 136, 252},  -- light blue
        {255, 255, 255}, -- white
    },
    [6] = { -- Level 6: Red/Gray
        {168, 0, 32},    -- dark red
        {120, 120, 120}, -- gray
        {255, 255, 255}, -- white
    },
    [7] = { -- Level 7: Purple/Blue
        {104, 68, 252},  -- purple
        {0, 88, 248},    -- blue
        {255, 255, 255}, -- white
    },
    [8] = { -- Level 8: Red
        {248, 56, 0},    -- orange-red
        {124, 8, 0},     -- dark red
        {255, 255, 255}, -- white
    },
    [9] = { -- Level 9: Orange/Red
        {248, 56, 0},    -- orange
        {252, 160, 68},  -- light orange
        {255, 255, 255}, -- white
    },
}

-- Get palette for a given level
function Constants.getPalette(level)
    return Constants.PALETTES[level % 10]
end

-- Get color for a piece type at a given level
function Constants.getPieceColor(pieceType, level)
    local palette = Constants.getPalette(level)
    local colorIndex = Constants.PIECE_COLOR_INDEX[pieceType]
    return palette[colorIndex]
end

-- UI layout (logical coords)
Constants.SCORE_X = 192
Constants.SCORE_Y = 24
Constants.LINES_X = 152
Constants.LINES_Y = 16
Constants.LEVEL_X = 192
Constants.LEVEL_Y = 160
Constants.NEXT_X = 196
Constants.NEXT_Y = 104
Constants.STATS_X = 8
Constants.STATS_Y = 72

-- Line clear animation
Constants.LINE_CLEAR_FRAMES = 20

-- Game over curtain
Constants.CURTAIN_FRAMES_PER_ROW = 4

return Constants
