-- Arduino IDE 2 no Neovim 0.13 para Windows.
-- Conserve este arquivo em lua/pontes/arduino.lua e carregue com require("pontes.arduino").
-- O módulo não baixa pacotes ao iniciar. A placa e a porta escolhidas valem para esta sessão.
local join = vim.fs.joinpath
local home = vim.env.USERPROFILE
local tools = join(vim.env.ProgramFiles or "C:/Program Files",
  "Arduino IDE", "resources", "app", "lib", "backend", "resources")
local cli = join(tools, "arduino-cli.exe")
local server = join(tools, "arduino-language-server.exe")
local clangd = join(tools, "clangd.exe")
local config = join(home, ".arduinoIDE", "arduino-cli.yaml")
local pasta = join(home, "OneDrive", "Projetos", "ESP32", "Arduino")
local placa = "esp32:esp32:esp32" -- ESP32 Dev Module
local porta = nil -- escolha pelo menu. Exemplo de valor fixo: "COM19"
local baud = 115200
local nome_lsp = "pontes_arduino"
local monitor, processo


-- Integração com vim-airline
local atualizar_barra = require("pontes.arduino_airline").iniciar(
  cli,
  config,
  function()
    return placa, porta
  end
)



local function aviso(msg, nivel)
  vim.notify("Arduino | " .. msg, nivel or vim.log.levels.INFO)
end
local function erro(msg) aviso(msg, vim.log.levels.ERROR) end
local function existe(path) return vim.fn.filereadable(path) == 1 end
local function comando(args)
  local argv = { cli, "--config-file", config }
  vim.list_extend(argv, args)
  return argv
end

-- Uma pasta por sketch. O .ino principal deve ter o mesmo nome da pasta.
local function raiz(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" or not file:lower():match("%.ino$") then return end
  local dir = vim.fs.dirname(vim.fs.normalize(file))
  if dir and existe(join(dir, vim.fs.basename(dir) .. ".ino")) then return dir end
end

-- O servidor é independente do ESP-Clangd. Arquivos .cpp de projetos IDF não são afetados.
local function iniciar_lsp(reiniciar)
  if not (existe(server) and existe(clangd) and existe(cli) and existe(config)) then
    return false
  end
  if reiniciar then vim.lsp.enable(nome_lsp, false) end
  local motor = clangd
  local esp = vim.lsp.config.esp_clangd
  if placa:match("^esp32:esp32:") and esp and type(esp.cmd) == "table" and existe(esp.cmd[1]) then
    motor = esp.cmd[1]
  end
  vim.lsp.config(nome_lsp, {
    cmd = { server, "-cli", cli, "-cli-config", config, "-clangd", motor, "-fqbn", placa },
    filetypes = { "arduino" },
    -- O servidor da IDE fica preso em initialize com o token enviado pelo Nvim 0.13.
    before_init = function(params)
      params.workDoneToken = nil
    end,
    root_dir = function(buf, on_dir)
      local dir = raiz(buf)
      if dir then on_dir(dir) end
    end,
    capabilities = {
      textDocument = { semanticTokens = vim.NIL },
      workspace = { semanticTokens = vim.NIL },
    },
  })
  vim.lsp.enable(nome_lsp)
  return true
end
iniciar_lsp(false)

-- Priorize as APIs da placa e das bibliotecas. Use palavras do arquivo como reserva.
local cmp = require("cmp")
cmp.setup.filetype("arduino", {
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "path" },
  }, {
    { name = "buffer" },
  }),
})
require("luasnip").filetype_extend("arduino", { "cpp" })

-- As chamadas usam listas de argumentos. Caminhos e nomes com espaços não passam pelo shell.
local function consulta(args, callback)
  local argv = comando(args)
  table.insert(argv, "--json")
  local ok, res = pcall(vim.system, argv, { text = true, timeout = 45000 }, vim.schedule_wrap(function(r)
    local valid, data = pcall(vim.json.decode, r.stdout or "")
    if r.code ~= 0 or not valid or type(data) ~= "table" then
      local msg = vim.trim(r.stderr or "")
      if msg == "" then msg = vim.trim(r.stdout or "") end
      erro(msg ~= "" and msg:sub(1, 1200) or "Falha na consulta ao Arduino CLI.")
      return
    end
    callback(data)
  end))
  if not ok then erro(tostring(res)) end
end
local function lista(x) return type(x) == "table" and x or {} end

-- Exibe a saída da CLI em um terminal. No fim, pressione q para fechar a janela.
local function rodar(args, dir, serial, sucesso)
  if processo and not serial then return erro("Aguarde o comando em andamento.") end
  vim.cmd("botright 13new")
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].bufhidden = "hide"
  vim.wo.number, vim.wo.relativenumber, vim.wo.signcolumn = false, false, "no"
  local ativo = true
  local ok, job = pcall(vim.fn.jobstart, comando(args), {
    cwd = dir or vim.fn.getcwd(),
    term = true,
    on_exit = vim.schedule_wrap(function(id, code)
      ativo = false
      if monitor == id then monitor = nil end
      if processo == id then processo = nil end
      if not serial then
        if code == 0 then
          aviso("Concluído. Use q para fechar a saída.")
          if sucesso then sucesso() end
        else
          erro("Código de saída " .. code .. ". Consulte o terminal.")
        end
      end
    end),
  })
  if not ok or job <= 0 then
    vim.api.nvim_buf_delete(buf, {force = true})
    return erro("Falha ao iniciar a CLI: " .. tostring(job))
  end
  if serial then monitor = job else processo = job end
  vim.keymap.set("n", "q", function()
    if ativo and not serial then return aviso("Aguarde o fim do comando.") end
    if ativo and serial then pcall(vim.fn.jobstop, job) end
    if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
  end, {buffer = buf, silent = true, desc = "Fechar terminal Arduino"})
  if serial then vim.cmd("startinsert") end
end




local function selecionar_porta(depois)

  consulta({"board", "list"}, function(data)

    local opcoes = {}

    for _, item in ipairs(lista(data.detected_ports)) do
      local p = item.port or {}
      if type(p.address) == "string" and p.address:upper():match("^COM%d+$") then
        local b = lista(item.matching_boards)[1]
        local rotulo = b and b.name or p.label or ""
        table.insert(opcoes, {endereco=p.address, nome=p.address .. "  " .. rotulo})
      end
    end

    table.insert(opcoes, {nome="Digitar uma porta COM..."})

    local function usar(s)
      if not s then return end
      s = vim.trim(s):upper()
      if not s:match("^COM%d+$") then return erro("Informe uma porta como COM19.") end
      porta = s
      atualizar_barra()
      aviso("Porta " .. porta)
      if depois then depois() end
    end

    vim.ui.select(opcoes, {prompt="Porta serial", format_item=function(p) return p.nome end}, function(p)
      if not p then return end
      if p.endereco then usar(p.endereco)
      else vim.ui.input({prompt="Porta COM: ", default=porta or "COM"}, usar) end
    end)
  end)

end




local function escolher_placa()

  vim.ui.input({prompt="Procurar placa instalada: ", default="ESP32 Dev Module"}, function(q)

    if not q then return end

    local args = {"board", "listall"}

    if vim.trim(q) ~= "" then table.insert(args, vim.trim(q)) end
    consulta(args, function(data)

      local opcoes = {}

      for _, b in ipairs(lista(data.boards)) do
        if type(b.fqbn) == "string" then table.insert(opcoes, b) end
      end

      if #opcoes == 0 then return erro("Placa não encontrada. Confira o pacote no Gerenciador de Placas da IDE.") end
      vim.ui.select(opcoes, {prompt="Placa da sessão", format_item=function(b)
        return b.name .. "  [" .. b.fqbn .. "]"
      end}, function(b)

        if b then
          placa = b.fqbn
          atualizar_barra(b.name)
          iniciar_lsp(true)
          aviso("Placa " .. placa)
        end

      end)
    end)
  end)

end

local function compilar(enviar)
  local dir = raiz(0)
  if not dir then return erro("Abra o .ino de uma pasta com o mesmo nome do sketch.") end
  if enviar and monitor then return erro("Encerre o monitor com Ctrl+C ou Esc e q antes de enviar.") end
  if vim.bo.modified then vim.cmd("update") end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].modified and vim.bo[buf].buftype == "" then
      local nome = vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
      if vim.startswith(nome:lower(), dir:lower() .. "/") then
        return erro("Salve também o arquivo " .. vim.fs.basename(nome) .. " antes de compilar.")
      end
    end
  end
  local function executar()
    local args = {"compile", "--fqbn", placa}
    if enviar then vim.list_extend(args, {"--port", porta, "--upload"}) end
    table.insert(args, dir)
    rodar(args, dir, false)
  end
  if enviar and not porta then selecionar_porta(executar) else executar() end
end

local function monitor_serial()
  if monitor then
    pcall(vim.fn.jobstop, monitor)
    return
  end
  if processo then return aviso("Aguarde o fim da compilação ou do envio.") end
  local function abrir()
    rodar({"monitor", "--port", porta, "--fqbn", placa, "--config", tostring(baud)}, raiz(0), true)
  end
  if porta then abrir() else selecionar_porta(abrir) end
end

local function buscar()
  vim.ui.input({prompt="Biblioteca ou cabeçalho .h: "}, function(q)
    if not q or vim.trim(q) == "" then return end
    q = vim.trim(q)
    if q:find("^%-") then return erro("Use o nome da biblioteca.") end
    if q:lower():match("%.h$") and not q:find("[:=]") then q = "provides:" .. q end
    consulta({"lib", "search", "--names", q}, function(data)
      local nomes = {}
      for _, lib in ipairs(lista(data.libraries)) do
        local nome = type(lib) == "table" and lib.name or lib
        if type(nome) == "string" then table.insert(nomes, nome) end
      end
      if #nomes == 0 then return aviso("Nenhum resultado. Tente o nome sem .h ou atualize o índice.") end
      table.sort(nomes)
      vim.ui.select(nomes, {prompt="Bibliotecas disponíveis"}, function(nome)
        if not nome then return end
        if vim.fn.confirm("Instalar " .. nome .. " e suas dependências no Arduino?", "&Sim\n&Cancelar", 2) == 1 then
          rodar({"lib", "install", "--no-overwrite", nome}, nil, false, function() iniciar_lsp(true) end)
        end
      end)
    end)
  end)
end

local function exemplos()
  vim.ui.input({prompt="Exemplos da biblioteca: ", default="Adafruit SSD1306"}, function(nome)
    if not nome or vim.trim(nome) == "" then return end
    if nome:find("^%-") then return erro("Use o nome da biblioteca.") end
    consulta({"lib", "examples", "--fqbn", placa, vim.trim(nome)}, function(data)
      local opcoes = {}
      for _, grupo in ipairs(lista(data.examples)) do
        for _, caminho in ipairs(lista(grupo.examples)) do
          local path = vim.fs.normalize(caminho)
          local arquivo = path
          if vim.fn.isdirectory(path) == 1 then arquivo = join(path, vim.fs.basename(path) .. ".ino") end
          if existe(arquivo) and arquivo:lower():match("%.ino$") then table.insert(opcoes, arquivo) end
        end
      end
      if #opcoes == 0 then return aviso("Nenhum exemplo .ino encontrado. Confira o nome e a instalação da biblioteca.") end
      table.sort(opcoes)
      vim.ui.select(opcoes, {prompt="Exemplos em leitura", format_item=vim.fs.basename}, function(path)
        if path then vim.cmd("view " .. vim.fn.fnameescape(path)) end
      end)
    end)
  end)
end

local function novo()
  vim.ui.input({prompt="Nome do sketch (letras, números e _): "}, function(nome)
    if not nome then return end
    nome = vim.trim(nome)
    if not nome:match("^[a-zA-Z][a-zA-Z0-9_]*$") or #nome > 63 then
      return erro("Comece com uma letra e use até 63 caracteres. Exemplo: MeuOLED")
    end
    local dir = join(pasta, nome)
    if vim.uv.fs_stat(dir) then return erro("A pasta já existe: " .. dir) end
    vim.fn.mkdir(pasta, "p")
    local ok, msg = pcall(vim.system, comando({"sketch", "new", nome}), {cwd=pasta, text=true}, vim.schedule_wrap(function(r)
      if r.code ~= 0 then return erro(r.stderr or r.stdout or "Erro criando sketch") end
      local path = join(dir, nome .. ".ino")
      if not existe(path) then return erro("Confira a saída da CLI: " .. (r.stdout or "")) end
      vim.cmd("edit " .. vim.fn.fnameescape(path))
      vim.cmd("lcd " .. vim.fn.fnameescape(dir))
    end))
    if not ok then erro(tostring(msg)) end
  end)
end

local acoes = {
  {"Verificar", "v", "Verificar e compilar", function() compilar(false) end},
  {"Enviar", "u", "Compilar e gravar na placa", function() compilar(true) end},
  {"Monitor", "m", "Abrir ou parar o monitor serial", monitor_serial},
  {"Porta", "p", "Selecionar porta serial", function() selecionar_porta() end},
  {"Placa", "b", "Escolher placa instalada", escolher_placa},
  {"Buscar", "l", "Buscar e instalar biblioteca", buscar},
  {"Instaladas", "i", "Listar bibliotecas, inclusive as da placa", function()
    rodar({"lib", "list", "--all", "--fqbn", placa}, nil, false)
  end},
  {"Exemplos", "e", "Abrir exemplo em leitura", exemplos},
  {"Novo", "n", "Criar um sketch", novo},
  {"Indice", nil, "Atualizar o índice de bibliotecas", function() rodar({"lib","update-index"}, nil, false) end},
  {"Reiniciar", nil, "Reiniciar o LSP do Arduino", function()
    if not iniciar_lsp(true) then erro("Confira os caminhos do servidor, CLI, clangd e YAML.") end
  end},
}

local function executar(acao)
  if not existe(cli) or not existe(config) then
    return erro("Confira o caminho da IDE e o arquivo .arduinoIDE/arduino-cli.yaml.")
  end
  acao[4]()
end
local function menu()
  vim.ui.select(acoes, {
    prompt = "Arduino  |  " .. placa .. "  |  " .. (porta or "porta a escolher"),
    format_item = function(a) return a[3] .. (a[2] and ("  [Espaço a " .. a[2] .. "]") or "") end,
  }, function(a) if a then executar(a) end end)
end

vim.api.nvim_create_user_command("Arduino", menu, {desc="Ações Arduino", force=true})
for _, a in ipairs(acoes) do
  vim.api.nvim_create_user_command("Arduino" .. a[1], function() executar(a) end, {desc=a[3], force=true})
end
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("PontesArduino", {clear=true}),
  pattern = "arduino",
  callback = function(ev)
    local function map(key, cmd, desc)
      vim.keymap.set("n", "<leader>a" .. key, "<cmd>Arduino" .. cmd .. "<CR>",
        {buffer=ev.buf, silent=true, desc=desc})
    end
    map("a", "", "Menu Arduino")
    for _, a in ipairs(acoes) do if a[2] then map(a[2], a[1], a[3]) end end
  end,
})

