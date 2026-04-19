_G.input_activo = false
vim.api.nvim_set_keymap("v", "<tab>", "<Esc><C-d>v", { noremap = true, silent = true })
vim.api.nvim_set_keymap("v", "<Space>", "<Esc><C-u>v", { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<Tab>', 'u', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<Space>' ,'<C-r>', { noremap = true, silent = true })
function _G.toggle_modex()
    --vim.api.nvim_set_keymap('i',';', '<Esc>', { noremap = true, silent = true })
    vim.api.nvim_set_keymap('n', '<Tab>', 'u', { noremap = true, silent = true })
    vim.api.nvim_set_keymap('n', '<Space>' ,'<C-r>', { noremap = true, silent = true })
    vim.api.nvim_set_keymap('n','<CR>', 'i', { noremap = true, silent = true })
    print('modo buscar : desactivado')   
end
vim.api.nvim_set_keymap("n", ";", ":lua _G.toggle_modex()<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("i", ";", "<Esc>:lua _G.toggle_modex()<CR>", { noremap = true, silent = true })
    
-- Atajos de teclado (Keymaps)
local function goto_visible_fold(dir)
    if dir == 1 then
        vim.cmd("normal! zj")
    else
        vim.cmd("normal! zk")
    end
end
vim.api.nvim_set_keymap("v", "<CR>", ":lua _G.toggle_modex()<CR>", { noremap = true, silent = true })
function _G.toggle_numero_on()
    local buf = vim.api.nvim_get_current_buf()
    local keys = { m= "8", n= "7", b= "9", u= "6", o= "5", p= "4", j= "3", k= "2", l= "1", h= "0" }
        for key, val in pairs(keys) do
            vim.api.nvim_buf_set_keymap(buf, "i", key, val, { noremap = true, silent = true })
        end
    vim.api.nvim_set_keymap("i", "a", "<Esc>:lua _G.toggle_numero_off()<CR>a", { noremap = true, silent = true })
end       
function _G.toggle_numero_off()       
    local buf = vim.api.nvim_get_current_buf() 
    local keys = { m= "8", n= "7", b= "9", u= "6", o= "5", p= "4", j= "3", k= "2", l= "1", h= "0" }
    for key, _ in pairs(keys) do
        -- Solo eliminar si el mapeo existe
        if vim.fn.maparg(key, "i", false, true).buffer == 1 then
            vim.api.nvim_buf_del_keymap(buf, "i", key)
        end
    end
    vim.api.nvim_set_keymap("i", "a", "a", { noremap = true, silent = true })
end

vim.api.nvim_set_keymap("i", "<Tab><BackSpace>", "<Esc>:lua _G.toggle_numero_on()<CR>a", { noremap = true, silent = true })

function _G.get_search_next()
vim.fn.feedkeys("/\\c" .. vim.fn.escape(pal_buscar, "/\\") .. "\n", "n")
end

vim.api.nvim_set_keymap('n','<CR>', 'i', { noremap = true, silent = true })

