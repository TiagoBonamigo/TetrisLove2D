local StateManager = {}
StateManager.__index = StateManager

function StateManager.new()
    local self = setmetatable({}, StateManager)
    self.stack = {}
    return self
end

function StateManager:current()
    return self.stack[#self.stack]
end

function StateManager:push(state)
    local current = self:current()
    if current and current.pause then
        current:pause()
    end
    self.stack[#self.stack + 1] = state
    if state.enter then
        state:enter()
    end
end

function StateManager:pop()
    local state = self.stack[#self.stack]
    if state and state.exit then
        state:exit()
    end
    self.stack[#self.stack] = nil

    local newCurrent = self:current()
    if newCurrent and newCurrent.resume then
        newCurrent:resume()
    end
end

function StateManager:switch(state)
    -- Replace current state
    local current = self.stack[#self.stack]
    if current and current.exit then
        current:exit()
    end
    self.stack[#self.stack] = state
    if state.enter then
        state:enter()
    end
end

function StateManager:update(dt)
    local state = self:current()
    if state and state.update then
        state:update(dt)
    end
end

function StateManager:draw()
    local state = self:current()
    if state and state.draw then
        state:draw()
    end
end

function StateManager:keypressed(key)
    local state = self:current()
    if state and state.keypressed then
        state:keypressed(key)
    end
end

function StateManager:keyreleased(key)
    local state = self:current()
    if state and state.keyreleased then
        state:keyreleased(key)
    end
end

function StateManager:focus(focused)
    local state = self:current()
    if state and state.focus then
        state:focus(focused)
    end
end

return StateManager
