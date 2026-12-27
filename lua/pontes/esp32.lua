-- =========================================================
-- Desenvolvimento embarcado - ESP32
-- ESP-IDF 6.1.1
-- =========================================================

local tools = "C:/Espressif/tools"

-- Servidor de linguagem fornecido pela Espressif
local clangd = tools
  .. "/esp-clangd/esp-21.1.3_20260408/esp-clangd/bin/clangd.exe"

-- Compiladores Xtensa autorizados para consulta
local drivers = tools
  .. "/xtensa-esp-elf/**/bin/xtensa-esp*-elf-g*.exe"

-- =========================================================
-- Language Server Protocol
-- =========================================================

vim.lsp.config("esp_clangd", {
  cmd = {
    clangd,
    "--background-index",
    "--query-driver=" .. drivers,
  },

  filetypes = {
    "c",
    "cpp",
  },

  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, "sdkconfig")

    if root and vim.uv.fs_stat(
      root .. "/build/compile_commands.json"
    ) then
      on_dir(root)
    end
  end,
})

vim.lsp.enable("esp_clangd")
