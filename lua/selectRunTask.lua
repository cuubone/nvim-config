local current_page = 1
local page_size = 5
local win_id, buf_id
local json_path = ".config/nvim/run_task.json" -- Ajusta la ruta si es necesario

-- Función para leer el JSON
local function read_info_json()
    local file = io.open(json_path, "r")
    if not file then
        print("Error: No se encontró info.json en " .. json_path)
        return nil
    end
    local content = file:read("*a")
    file:close()
    return vim.fn.json_decode(content)
end
local function write_info_json(data)
    local file = io.open(json_path, "w")
    if file then
        local json = vim.fn.json_encode(data)
        local lines = vim.fn.split(json, ",")
        file:write(table.concat(lines, ",\n"))
        file:close()
    end
end   
        
-- Generar la tabla de opciones dinámicamente
local function get_dynamic_options()
    local data = read_info_json()
    if not data then return {} end

    local dynamic_options = {}
    -- Ordenar las llaves para que no cambien de lugar en cada renderizado
    local keys = {}
    for k, _ in pairs(data) do
        if k ~= "current" then table.insert(keys, k) end
    end
    table.sort(keys)

    for _, key in ipairs(keys) do
        table.insert(dynamic_options, {
            label = "-> " .. key,
            action = function()
                data.current = key
                write_info_json(data)
                print("JSON actualizado: current = " .. key)
            end
        })
    end
    return dynamic_options
end

local options = {} -- Se llenará al abrir la ventana

local function close_window()
    if win_id and vim.api.nvim_win_is_valid(win_id) then
        vim.api.nvim_win_close(win_id, true)
    end
    win_id = nil
    buf_id = nil
end

_G.custom_menu_actions = {
    select_option = function()
        local cursor = vim.api.nvim_win_get_cursor(0)
        local selected_line = cursor[1]
        local option_idx = (current_page - 1) * page_size + selected_line
        
        local choice = options[option_idx]
        close_window()
        if choice then choice.action() end
    end,

    next_page = function()
        local total_pages = math.ceil(#options / page_size)
        current_page = (current_page % total_pages) + 1
        _G.show_selection_window(true)
    end,

    prev_page = function()
        local total_pages = math.ceil(#options / page_size)
        current_page = current_page - 1
        if current_page < 1 then current_page = total_pages end
        _G.show_selection_window(true)
    end,
    
    close = close_window
}

function _G.show_selection_window(is_update)
    if not is_update then
        options = get_dynamic_options() -- Cargar datos frescos del JSON
        current_page = 1
    end

    if #options == 0 then return end

    local start_idx = (current_page - 1) * page_size + 1
    local end_idx = math.min(start_idx + page_size - 1, #options)
    local page_lines = {}
    
    for i = start_idx, end_idx do
        table.insert(page_lines, " " .. options[i].label)
    end
    
    -- Información de estado
    local data = read_info_json()
    table.insert(page_lines, string.format("--- Active: %s (%d/%d) ---", data.current, current_page, math.ceil(#options/page_size)))

    if not buf_id or not vim.api.nvim_buf_is_valid(buf_id) then
        buf_id = vim.api.nvim_create_buf(false, true)
    end

    if not win_id or not vim.api.nvim_win_is_valid(win_id) then
        win_id = vim.api.nvim_open_win(buf_id, true, {
            relative = "editor",
            width = 35,
            height = #page_lines,
            row = math.floor((vim.o.lines - #page_lines) / 2),
            col = math.floor((vim.o.columns - 35) / 2),
            style = "minimal",
            border = "rounded",
            title = " Select Environment ",
            title_pos = "center"
        })
    end

    vim.api.nvim_buf_set_option(buf_id, "modifiable", true)
    vim.api.nvim_buf_set_lines(buf_id, 0, -1, false, page_lines)
    vim.api.nvim_buf_set_option(buf_id, "modifiable", false)

    local opts = { noremap = true, silent = true }
    vim.api.nvim_buf_set_keymap(buf_id, "n", "<CR>", ":lua _G.custom_menu_actions.select_option()<CR>", opts)
    vim.api.nvim_buf_set_keymap(buf_id, "n", "n", ":lua _G.custom_menu_actions.next_page()<CR>", opts)
    vim.api.nvim_buf_set_keymap(buf_id, "n", "p", ":lua _G.custom_menu_actions.prev_page()<CR>", opts)
    vim.api.nvim_buf_set_keymap(buf_id, "n", "q", ":lua _G.custom_menu_actions.close()<CR>", opts)
end

vim.api.nvim_create_user_command(
  'Selecttask',                -- nombre del comando
  function()                    -- acción que ejecuta
    _G.show_selection_window()
  end,
  {}                            -- opciones (vacías si no necesitas argumentos)
)
vim.cmd('cnoreabbrev selecttask Selecttask')
