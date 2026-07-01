-- main.lua
local date_time = {}
local current_field = 1
local fields = {"day", "month", "year", "hour", "min"}
local max_vals = {31, 12, 2099, 23, 59}
local min_vals = {1, 1, 2024, 0, 0}
local status_msg = "Use o D-Pad para navegar. A para Salvar, B para Sair."

function love.load()
    font = love.graphics.setNewFont(28)

    -- Puxa a hora atual que o Linux (ou o chip do V10) acha que é
    local t = os.date("*t")
    date_time = {
        day = t.day,
        month = t.month,
        year = t.year,
        hour = t.hour,
        min = t.min
    }
end

function love.draw()
    love.graphics.clear(0.1, 0.1, 0.15)

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Ajuste Manual de Relogio", 60, 40)

    local display_parts = {
        string.format("%02d", date_time.day), "/",
        string.format("%02d", date_time.month), "/",
        string.format("%04d", date_time.year), "   ",
        string.format("%02d", date_time.hour), ":",
        string.format("%02d", date_time.min)
    }

    local x = 80
    local y = 140
    local field_map = {1, nil, 2, nil, 3, nil, 4, nil, 5}

    -- Lógica para destacar de verde o campo selecionado
    for i, part in ipairs(display_parts) do
        if field_map[i] == current_field then
            love.graphics.setColor(0.2, 0.8, 0.2)
        else
            love.graphics.setColor(1, 1, 1)
        end

        love.graphics.print(part, x, y)
        x = x + font:getWidth(part) + 5
    end

    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.print(status_msg, 20, 260, 0, 0.6, 0.6)
end

function love.keypressed(key)
    if key == "right" or key == "d" then
        current_field = current_field + 1
        if current_field > 5 then current_field = 1 end
    elseif key == "left" or key == "a" then
        current_field = current_field - 1
        if current_field < 1 then current_field = 5 end

    elseif key == "up" or key == "w" then
        local f = fields[current_field]
        date_time[f] = date_time[f] + 1
        if date_time[f] > max_vals[current_field] then
            date_time[f] = min_vals[current_field]
        end
    elseif key == "down" or key == "s" then
        local f = fields[current_field]
        date_time[f] = date_time[f] - 1
        if date_time[f] < min_vals[current_field] then
            date_time[f] = max_vals[current_field]
        end

    -- Acionado pelo Botão A físico
    elseif key == "return" or key == "z" or key == "space" then
        local time_str = string.format('%04d-%02d-%02d %02d:%02d:00',
            date_time.year, date_time.month, date_time.day, date_time.hour, date_time.min)

        -- Salva na pasta temporária universal do Linux (Permissão total)
        local file = io.open("/tmp/new_time.txt", "w")
        if file then
            file:write(time_str)
            file:close()
        end

        status_msg = "Aplicando hora real..."
        love.timer.sleep(1.0)
        love.event.quit()

    -- Acionado pelo Botão B físico
    elseif key == "escape" or key == "x" or key == "backspace" then
        love.event.quit()
    end
end

-- Mapeamento nativo de gamepad para o LÖVE2D
function love.gamepadpressed(joystick, button)
    if button == "dpright" then love.keypressed("right")
    elseif button == "dpleft" then love.keypressed("left")
    elseif button == "dpup" then love.keypressed("up")
    elseif button == "dpdown" then love.keypressed("down")

    -- A MÁGICA DO LAYOUT: O LÖVE lê o padrão SDL (Xbox).
    -- Como a carcaça é Nintendo, invertemos 'a' e 'b' aqui.
    elseif button == "b" or button == "start" then love.keypressed("return")
    elseif button == "a" or button == "back" then love.keypressed("escape")
    end
end

-- Fallback caso o D-Pad do V10 seja mapeado como analógico (Hat)
function love.joystickhat(joystick, hat, direction)
    if direction == "r" then love.keypressed("right")
    elseif direction == "l" then love.keypressed("left")
    elseif direction == "u" then love.keypressed("up")
    elseif direction == "d" then love.keypressed("down")
    end
end
