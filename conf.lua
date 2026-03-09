function love.conf(t)
    t.title = "NES Tetris"
    t.version = "11.4"
    t.window.width = 768
    t.window.height = 720
    t.window.vsync = 1
    t.window.resizable = false

    -- Disable unused modules
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.touch = false
    t.modules.video = false
end
