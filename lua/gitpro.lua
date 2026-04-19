vim.keymap.set('n', 'kp', function()
  local fzf = require('fzf-lua')
  local file_dir = vim.fn.expand('%:p:h')

  -- Obtener ruta del repo (raíz)
  local git_root = vim.fn.systemlist("git -C " .. file_dir .. " rev-parse --show-toplevel")[1]
  if not git_root or git_root == "" then
    print("No estás en un repositorio git")
    return
  end

  -- Ruta del archivo relativa al repo
  local file = vim.fn.expand('%:p'):gsub("^" .. git_root .. "/", "")

  -- 1️⃣ Seleccionar branch
  fzf.fzf_exec("git -C " .. git_root .. " branch --all --format='%(refname:short)'", {
    prompt = "Branches❯ ",
    actions = {
      ["default"] = function(selected_branch)
        local branch = selected_branch[1]

        -- 2️⃣ Seleccionar commit
        fzf.fzf_exec(
          "git -C " .. git_root .. " log " .. branch .. " --pretty=format:'%h %s'",
          {
            prompt = "Commits❯ ",
            preview = "git -C " .. git_root .. " show {1}",
            actions = {
              ["default"] = function(selected_commit)
                local hash = selected_commit[1]:match("^(%S+)")

                -- 3️⃣ Verificar existencia
                local ok = vim.fn.system(
                  "git -C " .. git_root .. " cat-file -e " .. hash .. ":" .. file .. " 2>/dev/null"
                )

                if vim.v.shell_error ~= 0 then
                  print("El archivo no existe en ese commit")
                  return
                end

                -- 4️⃣ Obtener contenido
               local content = vim.fn.systemlist(
                  "git -C " .. git_root .. " show " .. hash .. ":" .. file
                )

                if not content or #content == 0 then
                  print("Archivo vacío o error")
                  return
                end

                -- 5️⃣ Crear buffer
                local current_ft = vim.bo.filetype
                local buf = vim.api.nvim_create_buf(false, true)

                vim.api.nvim_buf_set_lines(buf, 0, -1, false, content)
                vim.api.nvim_buf_set_name(buf, "Revision: " .. hash .. " - " .. file)

                vim.api.nvim_buf_set_option(buf, 'buftype', 'nofile')
                vim.api.nvim_buf_set_option(buf, 'bufhidden', 'wipe')
                vim.api.nvim_buf_set_option(buf, 'swapfile', false)
                vim.bo[buf].filetype= current_ft

                -- 6️⃣ Abrir vsplit
                vim.cmd("vsplit")
                vim.api.nvim_set_current_buf(buf)

                vim.bo.modifiable = false
                vim.bo.readonly = true
              end
            }
          }
        )
      end
    }
  })
end, { desc = "Git branches → commits → abrir archivo" })
    
 vim.keymap.set('n', 'ko', function()
  local fzf = require('fzf-lua')

  -- 📂 directorio del archivo actual
  local file_dir = vim.fn.expand('%:p:h')

  -- 🔍 obtener root del repo
  local git_root = vim.fn.systemlist("git -C " .. file_dir .. " rev-parse --show-toplevel")[1]

  if not git_root or git_root == "" then
    print("No estás en un repositorio git")
    return
  end

  -- 🔥 mover Neovim al repo (CLAVE)
  vim.cmd("cd " .. git_root)

  -- 📄 archivo actual relativo al repo
  local file = vim.fn.expand('%')

  -- 🌿 seleccionar rama
  fzf.fzf_exec("git branch --all --format='%(refname:short)'", {
    prompt = "Branch❯ ",
    actions = {
      ["default"] = function(selected)
        local branch = selected[1]

        -- 🔁 cambiar de rama
        local checkout = vim.fn.system("git checkout " .. branch)

        if vim.v.shell_error ~= 0 then
          print("Error al cambiar de rama")
          print(checkout)
          return
        end

        print("Cambiado a rama: " .. branch)

        -- ✍️ pedir mensaje
        vim.ui.input({ prompt = "Commit message: " }, function(msg)
          if not msg or msg == "" then
            print("Commit cancelado")
            return
          end

          -- ➕ git add
          vim.fn.system("git add " .. vim.fn.shellescape(file))
          print("Archivo agregado: " .. file)

          -- 💾 commit
          local result = vim.fn.system(
            "git commit -m " .. vim.fn.shellescape(msg)
          )

          print(result)
        end)
      end
    }
  })
end, { desc = "Seleccionar rama → add → commit" })
    
--funcion para crear nodos c++
local function enviar_socket(msg)
  vim.fn.system({'nc', '-q', '0', '127.0.0.1', '7002'}, msg)
end

-- Ejemplo de comandos personalizados:
vim.keymap.set('n', 'a', function()
  enviar_socket("cerrar")
  print("Comando de cierre enviado")
end, {})
    
vim.keymap.set('n', '`', function()
  enviar_socket("manuel")
  print("Comando de manuel enviado")
end, {})
