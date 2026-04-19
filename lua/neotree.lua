vim.keymap.set('n', 'kt', function()
  vim.fn.setreg('+', vim.fn.expand('%:p:h'))
  print('ruta copiada')
end, { desc = "Copiar carpeta del buffer actual" })

-- Configuración básica de Neo-tree
require("neo-tree").setup({
  close_if_last_window = true,
  renderers = {
    directory = {
      { "indent" },
      { "icon" },
      { "current_filter" },
      { "name", use_git_status_colors = false },
    },
    file = {
      { "indent" },
      { "icon" },
      { "name", use_git_status_colors = false },
      -- { "git_status" }, <-- Comenta o borra esta línea
    },
  },
  filesystem = {
    filtered_items = {
      hide_dotfiles = false,
      hide_gitignored = true,
    },
  },
    use_default_mappings = false, -- desactiva los mappings por defecto
  window = {
    mappings = {
      [";"]  = "navigate_up",     -- moverte al directorio padre
      ["<Tab>"] = "set_root",        -- entrar en el directorio
      ["<CR>"]    = "open",            -- abrir archivo
      ["q"]       = "close_window",    -- cerrar Neo-tree
    ["a"]        = "add",             -- crear nuevo archivo o directorio
    ["r"]        = "rename",          -- renombrar archivo/directorio
    ["d"]        = "delete",          -- eliminar archivo/directorio
    -- 📋 COPIAR / PEGAR
      ["c"] = "copy",   -- copiar
      ["x"] = "cut",    -- cortar / mover
      ["p"] = "paste",  -- pegar   
    }
  }
})

-- Abrir Neo-tree en la carpeta del buffer actual
vim.keymap.set("v", "x", function()
  local path = vim.fn.expand("%:p:h")
  vim.cmd("Neotree dir=" .. path)
end, { desc = "Abrir Neo-tree en la carpeta del buffer actual" })



local input_buf, input_win , mode , relative
_G.path_filex = "None Path"
_G.pathg_file_sel = "manuel"
function _G.input_add_git_config()
  input_buf = vim.api.nvim_create_buf(false, true)
  input_win = vim.api.nvim_open_win(input_buf, true, {
    relative = "editor",
    width = 60,
    height = 1,
    row = vim.o.lines - 4,
    col = 2,
    style = "minimal",
    border = "rounded",
  })
  vim.bo[input_buf].buftype = "prompt"
  if mode == "add_path" then
    vim.fn.prompt_setprompt(input_buf,
    "set esta carpeta de git work? (Space=Yes) : "
  )
  elseif mode == "add_file" then
    vim.fn.prompt_setprompt(input_buf,
        "path work : " .. path_filex .. " ? (Space=Yes) : " 
    )
  else
    vim.fn.prompt_setprompt(input_buf,
    "no existe git json , lo creamoes? (Space=Yes) : "
  )
  end

  vim.keymap.set("i", "<Space>", function()
    _G.add_file_git()
  end, {buffer = input_buf})

  vim.keymap.set("i", "<CR>", function()
    _G.close_inputx()
  end, {buffer = input_buf})

  vim.cmd("startinsert")
end
        
function _G.close_inputx()
    vim.api.nvim_win_close(input_win, true)
    vim.api.nvim_buf_delete(input_buf, { force = true })
  print("Proceso terminado :)")
end
local function add_to_pathx(new_element)
    local path = _G.path_filex .. "/data_git.json"
    -- 1. Leer el archivo actual
    local file = io.open(path, "r")
    if not file then 
        print("El archivo no existe.")
        return 
    end
    
    local content = file:read("*a")
    file:close()
    
    -- 2. Decodificar el contenido JSON a una tabla de Lua
    local data = vim.fn.json_decode(content)
    
    -- 3. Verificar si el elemento ya existe en la lista 'pathx'
    local exists = false
    for _, value in ipairs(data.file_path) do
        if value == new_element then
            exists = true
            break
        end
    end
    
    -- 4. Si no existe, agregarlo y guardar
    if not exists then
        table.insert(data.file_path, new_element)
        
        -- Volver a codificar y escribir el archivo
        local write_file = io.open(path, "w")
        if write_file then
            write_file:write(vim.fn.json_encode(data))
            write_file:close()
            print("Elemento '" .. new_element .. "' agregado con éxito.")
        end
    else
        print("El elemento '" .. new_element .. "' ya existe en la lista.")
    end
end

function _G.add_file_git()
    if mode == "create_git_json" then
        local path = _G.path_filex .. "/data_git.json"
        local data = {
            file_path = {},
            path_url = "po.com"
        }

        -- 2. Asegurarse de que el directorio exista (crea 'path/' si no existe)
        local dir = vim.fn.fnamemodify(path, ":h")
        vim.fn.mkdir(dir, "p")

        -- 3. Codificar la tabla a formato JSON
        local json_content = vim.fn.json_encode(data)

        -- 4. Escribir el archivo
        local file = io.open(path, "w")
        if file then
            file:write(json_content)
            file:close()
            print("Archivo creado con éxito en: " .. path)
        else
            print("Error: No se pudo escribir el archivo.")
        end
        _G.close_inputx()       
    elseif mode == "add_file" then     
                
        local path = _G.path_filex
        local file = _G.pathg_file_sel
        relative = file:match("^" .. path .. "/(.+)$")
        vim.fn.prompt_setprompt(input_buf,
        "agregamos " .. relative .. " ? (Space=Yes) : "
            
        )
	mode = 'set_file'
    elseif mode == "set_file" then
        add_to_pathx(relative)
        _G.close_inputx()
    else
        _G.close_inputx()
    end  
end
vim.api.nvim_create_autocmd("FileType", {
  pattern = "neo-tree",
  callback = function()
    vim.keymap.set("n", "s", function()
      local state = require("neo-tree.sources.manager").get_state("filesystem")
      local node = state.tree:get_node()
      if node and node.path then
        -- Obtener solo la carpeta contenedora
        local parent = vim.fn.fnamemodify(node.path, ":h")
        _G.path_filex = parent
        local filepath = _G.path_filex .. "/data_git.json"
        local ok, content = pcall(vim.fn.readfile, filepath)
        if not ok then
          mode = "create_git_json"
          _G.input_add_git_config()
        else       
          mode = "add_path"
          _G.input_add_git_config()
        end
      else
        print("No hay archivo seleccionado")
      end
    end, { buffer = true })
  end,
})
    
        
vim.api.nvim_create_autocmd("FileType", {
  pattern = "neo-tree",
  callback = function()
    vim.keymap.set("n", "z", function()
          
      local state = require("neo-tree.sources.manager").get_state("filesystem")
      local node = state.tree:get_node()
      if node and node.path then
        local parent = node.path
        _G.pathg_file_sel = parent
        mode = "add_file"       
        _G.input_add_git_config()
      else
        print("No hay archivo seleccionado")
      end
    end, { buffer = true })
  end,
})
    
--neo-tree - context : 
--vim.keymap.set("n", "s", function() -> create git jon - add path
--vim.keymap.set("n", "z", function() -> add file git
--:Neotree filesystem reveal -> refresh neo-tree
