-- Integra o menu de pontes.arduino ao vim-airline, sem mudar o tema.
local M = {}

function M.iniciar(cli, config, ler_selecao)
  local grupo = vim.api.nvim_create_augroup("PontesArduinoAirline", { clear = true })
  local nomes = { ["esp32:esp32:esp32"] = "ESP32 Dev Module" }
  local versao = "..."
  local consultado = false

  -- A placa e a porta continuam pertencendo a pontes.arduino.
  local function atualizar(nome)
    local placa, porta = ler_selecao()
    if placa and type(nome) == "string" and nome ~= "" then
      nomes[placa] = nome:gsub("%c", " ")
    end
    vim.g.pontes_arduino_status = ("| %s | %s | CLI %s"):format(
      porta or "Sem porta", nomes[placa] or placa or "Sem placa", versao
    )
    vim.cmd("redrawstatus!")
  end

  -- O CLI roda em segundo plano na primeira abertura de um sketch.
  local function consultar_versao()
    if consultado then return end
    consultado = true
    local args = { cli, "--config-file", config, "version", "--json" }
    local ok = pcall(vim.system, args, { text = true, timeout = 5000 },
      vim.schedule_wrap(function(resultado)
        local valido, info = pcall(vim.json.decode, resultado.stdout or "")
        local v = resultado.code == 0 and valido and type(info) == "table" and info.VersionString
        versao = type(v) == "string" and v ~= "" and v or "?"
        atualizar()
      end)
    )
    if not ok then
      versao = "?"
      atualizar()
    end
  end

  -- O vim-airline monta a seção X na inicialização. Preserva o texto original.
  local trecho = [[%( %{&filetype ==# 'arduino' ? g:pontes_arduino_status : ''}%)]]
  local function integrar()
    local x = vim.g.airline_section_x
    if type(x) ~= "string" or x:find("pontes_arduino_status", 1, true) then
      return false
    end
    vim.g.airline_section_x = x .. trecho
    return true
  end

  atualizar()
  vim.api.nvim_create_autocmd("User", {
    group = grupo,
    pattern = "AirlineAfterInit",
    callback = function() integrar() end,
  })
  if integrar() and vim.fn.exists("*airline#update_statusline") == 1 then
    vim.fn["airline#update_statusline"]()
  end

  vim.api.nvim_create_autocmd("FileType", {
    group = grupo,
    pattern = "arduino",
    callback = consultar_versao,
  })
  if vim.bo.filetype == "arduino" then consultar_versao() end
  return atualizar
end

return M
