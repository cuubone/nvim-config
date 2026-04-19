
-- En modo normal: marcar posición con 'm'
vim.api.nvim_set_keymap('n', 'd', 'mx', { noremap = true, silent = true })

-- En modo normal: seleccionar desde marca 'a' hasta cursor
vim.api.nvim_set_keymap('n', 'i',"V`x", { noremap = true, silent = true })
        
            

local original_buf = nil
local original_win = nil
local input_buf = nil
local input_win = nil
local bufnr = nil
local ns_id = nil
local labels = {} 
local label_map = {}
local current_label_idx = 1

function _G.smart_jump_letras()
    bufnr = vim.api.nvim_get_current_buf()
    ns_id = vim.api.nvim_create_namespace("SmartJumpFolds")
    
    for i = 97, 122 do table.insert(labels, string.char(i)) end
    for i = 65, 90 do table.insert(labels, string.char(i)) end

    local first_line = vim.fn.line("w0")
    local last_line = vim.fn.line("w$")

    -- 1. Dibujar etiquetas considerando Folds
    local line = first_line
    while line <= last_line and current_label_idx <= #labels do
        local fold_end = vim.fn.foldclosedend(line)
        
        -- Guardamos la relación etiqueta -> línea
        local char = labels[current_label_idx]
        label_map[char] = line
        
        -- Colocamos el texto virtual
        vim.api.nvim_buf_set_extmark(bufnr, ns_id, line - 1, 0, {
            virt_text = {{ " " .. char .. " ", "Search" }},
            virt_text_pos = "overlay",
        })

        current_label_idx = current_label_idx + 1
        
        -- Si la línea es parte de un fold, saltamos al final del fold
        if fold_end ~= -1 then
            line = fold_end + 1
        else
            line = line + 1
        end
    end

    vim.cmd("redraw")
end
function _G.input_flash_line()
    smart_jump_letras() 
    original_buf = vim.api.nvim_get_current_buf()
    original_win = vim.api.nvim_get_current_win()

    input_buf = vim.api.nvim_create_buf(false, true)

    local width, height = 30, 1
    local row, col = 0, vim.o.columns - width

    input_win = vim.api.nvim_open_win(input_buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    vim.bo[input_buf].buftype = "prompt"
    vim.fn.prompt_setprompt(input_buf, "Buscar: ")
    -- Space → buscar y cerrar
    vim.keymap.set("i", "<Space>", function()
        _G.set_line_select()
    end, { buffer = input_buf })
    vim.cmd("startinsert")
end
function _G.set_line_select()
    local line = vim.api.nvim_get_current_line()
    local input = line:gsub("^Buscar:%s*", "")
    if input == "" then return end
    vim.api.nvim_win_close(input_win, true)
    vim.api.nvim_buf_delete(input_buf, { force = true })
        
    -- 3. Lógica de salto o selección
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
    if input:match("^%d+$") then
        vim.cmd(input)   
        print("es un numero")   
    elseif #input == 1 then
        local target_ln = label_map[input]
        if target_ln then
            vim.api.nvim_win_set_cursor(0, {target_ln, 0})
        end
    elseif #input >= 2 then
        local start_ln = label_map[input:sub(1, 1)]
        local end_ln = label_map[input:sub(2, 2)]

        if start_ln and end_ln then
            -- Si el destino es un fold, queremos seleccionar hasta el final del fold
           local final_destination = vim.fn.foldclosedend(end_ln)
            if final_destination == -1 then final_destination = end_ln end
            
            vim.api.nvim_win_set_cursor(0, {start_ln, 0})
            vim.cmd("normal! V")
            vim.api.nvim_win_set_cursor(0, {final_destination, 0})
        end
    end
    labels = {} 
    label_map = {}
    current_label_idx = 1
end
 
vim.api.nvim_set_keymap("n", "f", ":lua _G.input_flash_line()<CR>" ,{ noremap = true, silent= true})
vim.api.nvim_set_keymap("v", "f", "<Esc>:lua _G.input_flash_line()<CR>" ,{ noremap = true, silent= true})
--resaltado de sintaxis para files .pe
vim.filetype.add({
  extension = {
    pe = 'pelenguaje',
  },
})
    
function _G.input_tab_switch()
    original_buf = vim.api.nvim_get_current_buf()
    original_win = vim.api.nvim_get_current_win()

    input_buf = vim.api.nvim_create_buf(false, true)

    local width, height = 15, 1
    local row, col = 0, vim.o.columns - width

    input_win = vim.api.nvim_open_win(input_buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    vim.bo[input_buf].buftype = "prompt"
    vim.fn.prompt_setprompt(input_buf, "Tab: ")
    -- Space → buscar y cerrar
    vim.api.nvim_buf_set_keymap(input_buf,"i","m","8",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","n","7",{ noremap = true, silent = true}) 
    vim.api.nvim_buf_set_keymap(input_buf,"i","b","9",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","u","6",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","p","4",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","o","5",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","h","0",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","j","3",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","k","2",{ noremap = true, silent = true})
    vim.api.nvim_buf_set_keymap(input_buf,"i","l","1",{ noremap = true, silent = true})
    vim.keymap.set("i", "<Space>", function()
        _G.go_tab()
    end, { buffer = input_buf })
    vim.cmd("startinsert")
end
function _G.go_tab()
    local line = vim.api.nvim_get_current_line()
    local input = line:gsub("^Tab:%s*", "")
    vim.api.nvim_win_close(input_win, true)
    vim.api.nvim_buf_delete(input_buf, { force = true })
    if input == "" then 
        vim.cmd("tabnext")    
    else
        vim.fn.feedkeys(input .. "gt", "n")
    end   
end

vim.api.nvim_set_keymap("n", "m", ":lua _G.input_tab_switch()<CR>" ,{ noremap = true, silent= true})
    
       
    
function _G.input_between_selection()
    original_buf = vim.api.nvim_get_current_buf()
    original_win = vim.api.nvim_get_current_win()

    input_buf = vim.api.nvim_create_buf(false, true)

    local width, height = 15, 1
    local row, col = 0, vim.o.columns - width

    input_win = vim.api.nvim_open_win(input_buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    vim.bo[input_buf].buftype = "prompt"
    vim.fn.prompt_setprompt(input_buf, "select: ")
    -- Space → buscar y cerrar
    vim.keymap.set("i", "<Space>", function()
        _G.select_between_input_prompt()
    end, { buffer = input_buf })
    vim.keymap.set("i", "<CR>", function()
        _G.select_tag_html()
    end, { buffer = input_buf })
    vim.cmd("startinsert")
end
function _G.select_tag_html()
    vim.api.nvim_win_close(input_win, true)
    vim.api.nvim_buf_delete(input_buf, { force = true })
    vim.cmd("normal! vitl")
end           
function _G.select_between_input_prompt()

    local line = vim.api.nvim_get_current_line()
    local input = line:gsub("^select:%s*", "")
    vim.api.nvim_win_close(input_win, true)
    vim.api.nvim_buf_delete(input_buf, { force = true })
  -- Cancelar si el input es vacío o inválido
  if #input < 1 then return end

  local char1 = input:sub(1, 1)
  local char2 = #input >= 2 and input:sub(2, 2) or char1

  -- Intentar usar la lógica nativa de Neovim 'vi' + delimitador
  -- Esto funciona para (), [], {}, <>, ", ', `
  local pairs = {
    ["("] = ")", [")"] = "(",
    ["{"] = "}", ["}"] = "{",
    ["["] = "]", ["]"] = "[",
    ["<"] = ">", [">"] = "<"
  }

  local target = char1
  -- Si el usuario puso'sdf sdfsdf' el de cierre (ej: ')'), Neovim entiende 'vi)'
  -- Si es un par especial, lo normalizamos
  if pairs[char1] then
    target = char1
  elseif char1 == char2 then
    target = char1
  else
    -- Para delimitadores personalizados (no estándar)
    -- Usamos una búsqueda manual más precisa
    local start_pos = vim.fn.searchpos('\\V' .. char1, 'bnW')
    local end_pos = vim.fn.searchpos('\\V' .. char2, 'nW')

    if start_pos[1] == 0 or end_pos[1] == 0 then
      print("No se encontraron los delimitadores")
      return
    end

    -- Posicionarse después del inicio y seleccionar hasta antes del fin
    vim.api.nvim_win_set_cursor(0, start_pos)
    vim.cmd("normal! l")
    vim.cmd("normal! v")
    vim.fn.cursor(end_pos[1], end_pos[2])
    return
  end

  -- Ejecutar la selección visual interna de Vim
  local success, _ = pcall(vim.cmd, 'normal! vi' .. target)
  vim.cmd("normal! l")
     
  if not success then
    print("No se pudo realizar la selección")
  end
end

vim.keymap.set("n", "v", _G.input_between_selection, { noremap = true, silent = true })
