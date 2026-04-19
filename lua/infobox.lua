local current_page = 1
local page_size = 5
local win_id, b_id
local current_filepath = nil
local file_dir = nil
local info_win= nil
local info_buf = nil
local infopage = 1
local info_size = 6
-- Datos informativos
local shortcuts = {
    { key = "term: enter-s      ", action = "start pos" },
    { key = "term: enter-d      ", action = "end pos" },
    { key = "term: enter-backSpc", action = "normal" },
    { key = "term: enter-tab    ", action = "enter" },
    { key = "term: enter-space  ", action = "scroll" },
    { key = "term: enter-o      ", action = "moveWord" },
    { key = "term: ;            ", action = "reset" },
    { key = "<tab>e", action = "Escribe '_'" },
    { key = "<tab>z", action = "Escribe '-'" },
    { key = "<tab>x", action = "Escribe '/'" },
    { key = "<tab>c", action = "Escribe '<'" },
    { key = "<tab>f", action = "Escribe '>'" },
    { key = "<tab>p", action = "Escribe '()'" },
    { key = "<tab>o", action = "Escribe '{}'" },
    { key = "<tab>k", action = "Escribe '' " },
    { key = "<tab>j", action = "Escribe '+'" },
    { key = "<tab>n", action = "Escribe '*'" },
    { key = "<tab>m", action = "Escribe '!'" },
    { key = "<tab>b", action = "Escribe '#'" },
    { key = "<tab>h", action = "Escribe '%'" },
    { key = "<tab>l", action = 'Escribe " ' },
    { key = "<tab>y", action = "Escribe \\ " },   -- Crear el buffer si no existe
}
vim.api.nvim_create_user_command(
  'Infowindow',                -- nombre del comando
  function()                    -- acción que ejecuta
    show_info_window()
  end,
  {}                            -- opciones (vacías si no necesitas argumentos)
)
vim.cmd('cnoreabbrev info Infowindow')
    
function show_info_window()
    if not info_buf or not vim.api.nvim_buf_is_valid(info_buf) then
        info_buf = vim.api.nvim_create_buf(false, true)
    end

    -- Calcular elementos de la página actual
    local total_pages = math.ceil(#shortcuts / info_size)
    local start_idx = (infopage - 1) * info_size + 1
    local end_idx = math.min(start_idx + info_size - 1, #shortcuts)

    local lines = { "Atajos disponibles (Página " .. infopage .. " de " .. total_pages .. "):" }
    for i = start_idx, end_idx do
        local shortcut = shortcuts[i]
        table.insert(lines, string.format("%s  →  %s", shortcut.key, shortcut.action))
    end
    if total_pages > 1 then
        table.insert(lines, "")
    end

    -- Configurar la ventana flotante
    local win_opts = {
        relative = "editor",
        width = 50,
        height = #lines,
        row = math.floor((vim.o.lines - #lines) / 2),
        col = math.floor((vim.o.columns - 50) / 2),
        style = "minimal",
        border = "rounded",
    }

    -- Crear la ventana flotante si no existe
    if not info_win or not vim.api.nvim_win_is_valid(info_win) then
        info_win = vim.api.nvim_open_win(info_buf, true, win_opts)
    end

    -- Hacer el buffer modificable temporalmente
    vim.api.nvim_buf_set_option(info_buf, "modifiable", true)

    -- Escribir los datos en el buffer
    vim.api.nvim_buf_set_lines(info_buf, 0, -1, false, lines)

    -- Configurar el buffer como no modificable nuevamente
    vim.api.nvim_buf_set_option(info_buf, "modifiable", false)

    -- Configurar teclas para la ventana
    vim.api.nvim_buf_set_keymap(info_buf, "n", "q", ":lua _G.close_info_window()<CR>", { noremap = true, silent = true })
    if total_pages > 1 then
        vim.api.nvim_buf_set_keymap(info_buf, "n", "<Tab>", ":lua _G.next_info_page()<CR>", { noremap = true, silent = true })
        vim.api.nvim_buf_set_keymap(info_buf, "n", "<Space>", ":lua _G.previous_info_page()<CR>", { noremap = true, silent = true })
    end
end

-- Función para avanzar a la siguiente página
function _G.next_info_page()
    local total_pages = math.ceil(#shortcuts / info_size)
    infopage = infopage + 1
    if infopage > total_pages then
        infopage = 1 -- Volver a la primera página
    end
    _G.show_info_window()
end
-- Función para retroceder a la página anterior
function _G.previous_info_page()
    local total_pages = math.ceil(#shortcuts / info_size)
    infopage = infopage - 1
    if infopage < 1 then
        infopage = total_pages -- Ir a la última página
    end
    _G.show_info_window()
end

-- Función para cerrar la ventana flotante
function _G.close_info_window()
    if info_win and vim.api.nvim_win_is_valid(info_win) then
        vim.api.nvim_win_close(info_win, true)
    end
    info_win = nil
    info_buf = nil
    infopage = 1
end



