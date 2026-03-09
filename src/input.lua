local Constants = require("src.constants")

local Input = {}
Input.__index = Input

function Input.new()
    local self = setmetatable({}, Input)

    -- DAS state for left/right
    self.dasDirection = 0  -- -1 = left, 1 = right, 0 = none
    self.dasCounter = 0
    self.dasCharged = false

    -- Key states (updated each frame)
    self.keys = {
        left = false,
        right = false,
        down = false,
        rotateCW = false,
        rotateCCW = false,
        start = false,
    }

    -- Previous frame key states (for edge detection)
    self.prevKeys = {
        left = false,
        right = false,
        down = false,
        rotateCW = false,
        rotateCCW = false,
        start = false,
    }

    -- Key mappings
    self.keyMap = {
        left = {"left"},
        right = {"right"},
        down = {"down"},
        rotateCW = {"x", "up"},
        rotateCCW = {"z"},
        start = {"return"},
    }

    return self
end

function Input:update()
    -- Save previous state
    for k, v in pairs(self.keys) do
        self.prevKeys[k] = v
    end

    -- Read current key states
    for action, keys in pairs(self.keyMap) do
        self.keys[action] = false
        for _, key in ipairs(keys) do
            if love.keyboard.isDown(key) then
                self.keys[action] = true
                break
            end
        end
    end

    -- DAS logic for horizontal movement
    local leftPressed = self.keys.left
    local rightPressed = self.keys.right

    -- Determine current direction
    local newDir = 0
    if leftPressed and not rightPressed then
        newDir = -1
    elseif rightPressed and not leftPressed then
        newDir = 1
    end

    if newDir ~= self.dasDirection then
        -- Direction changed, reset DAS
        self.dasDirection = newDir
        self.dasCounter = 0
        self.dasCharged = false
    elseif newDir ~= 0 then
        self.dasCounter = self.dasCounter + 1
    end
end

-- Returns horizontal movement for this frame: -1, 0, or 1
function Input:getHorizontalMove()
    if self.dasDirection == 0 then
        return 0
    end

    -- First frame of press: always move
    if self.dasCounter == 0 then
        return self.dasDirection
    end

    -- Initial delay
    if self.dasCounter == Constants.DAS_INITIAL then
        self.dasCharged = true
        return self.dasDirection
    end

    -- Auto-repeat after charge
    if self.dasCharged and (self.dasCounter - Constants.DAS_INITIAL) % Constants.DAS_REPEAT == 0 then
        return self.dasDirection
    end

    return 0
end

-- Returns true on the frame a key is first pressed
function Input:justPressed(action)
    return self.keys[action] and not self.prevKeys[action]
end

-- Returns true if key is currently held
function Input:isDown(action)
    return self.keys[action]
end

return Input
