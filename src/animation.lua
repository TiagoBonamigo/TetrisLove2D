local Constants = require("src.constants")

local Animation = {}
Animation.__index = Animation

-- Line clear flash animation
function Animation.newLineClear(lines)
    return {
        type = "lineclear",
        lines = lines,
        frame = 0,
        duration = Constants.LINE_CLEAR_FRAMES,
        done = false,
    }
end

function Animation.updateLineClear(anim)
    anim.frame = anim.frame + 1
    if anim.frame >= anim.duration then
        anim.done = true
    end
end

-- Returns true if lines should be shown as white (flash effect)
function Animation.isFlashing(anim)
    if not anim or anim.done then return false end
    -- Flash every 4 frames
    return math.floor(anim.frame / 4) % 2 == 0
end

-- Game over curtain animation
function Animation.newCurtain()
    return {
        type = "curtain",
        currentRow = Constants.GRID_ROWS - 1,  -- start from bottom
        frameCounter = 0,
        framesPerRow = Constants.CURTAIN_FRAMES_PER_ROW,
        done = false,
    }
end

function Animation.updateCurtain(anim, board)
    if anim.done then return end

    anim.frameCounter = anim.frameCounter + 1
    if anim.frameCounter >= anim.framesPerRow then
        anim.frameCounter = 0
        board:fillRow(anim.currentRow)
        anim.currentRow = anim.currentRow - 1
        if anim.currentRow < 0 then
            anim.done = true
        end
    end
end

return Animation
