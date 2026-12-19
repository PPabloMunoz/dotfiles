-- Vanilla Neovim config.
--
-- No framework: options, keymaps, LSP, formatting, completion, statusline,
-- folding and treesitter highlighting are all built-in Neovim. The only
-- plugins are kept deliberately, installed with the built-in
-- vim.pack (lockfile: nvim-pack-lock.json next to this file):
--
--   fff                    fuzzy file finder + live grep
--   oil.nvim               file explorer (edit the filesystem as a buffer)
--   mini.icons             file-type icons for oil and fff
--   vim-tmux-navigator     <C-hjkl> across vim/tmux panes (plugin defaults)
--   tokyonight.nvim        tokyonight-night colorscheme
--   mason.nvim             LSP/formatter binaries (gopls, jsonls, ts_ls, astro, ...)
--   SchemaStore.nvim       JSON schema catalog data for jsonls/yamlls
--   conform.nvim           formatting (prettierd, taplo, sqlfluff; LSP fallback)
--
-- Treesitter: the engine is built-in (vim.treesitter). Parsers are .so
-- files built by scripts/build-parsers.sh into site/parser/ of the data
-- dir; queries are vendored as plain .scm files under queries/ here.
-- Languages with bundled parsers (c, lua, markdown, vim, diff, query)
-- need neither. There is no treesitter indent or textobjects plugin.

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- oil.nvim replaces netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.tmux_navigator_disable_netrw_workaround = 1

-- Options -------------------------------------------------------------------

local opt = vim.opt

opt.autowrite = true
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.completeopt = { "menu", "menuone", "noinsert", "noselect" }
opt.conceallevel = 2
opt.confirm = true
opt.cursorline = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.colorcolumn = "100"
opt.fillchars = { foldopen = "▾", foldclose = "▸", fold = " ", foldsep = " ", diff = "╱", eob = " " }
opt.foldlevel = 99
opt.foldmethod = "indent"
opt.foldtext = ""
opt.formatoptions = "jcroqlnt"
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep"
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "nosplit"
opt.jumpoptions = "view"
opt.laststatus = 3
opt.linebreak = true
opt.mouse = "a"
opt.number = true
opt.ruler = false
opt.relativenumber = true
opt.scrolloff = 4
opt.sidescrolloff = 8
opt.shortmess:append({ W = true, I = true, c = true, C = true })
opt.showmode = false -- mode is in the statusline
opt.signcolumn = "yes"
opt.smartindent = true
opt.smoothscroll = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.splitright = true
opt.spelllang = { "en" }
opt.termguicolors = true
opt.timeoutlen = 300
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 250
opt.virtualedit = "block"
opt.wildmode = "longest:full,full"
opt.winminwidth = 5
opt.wrap = false
opt.pumheight = 10

-- Plugins (vim.pack) ----------------------------------------------------------
-- fff: (re)download/build its native binary whenever the plugin changes.
-- Registered before vim.pack.add() so the hook also fires on first install.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "fff" and (ev.data.kind == "install" or ev.data.kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("fff")
      end
      require("fff.download").download_or_build_binary()
    end
  end,
})

vim.pack.add({
  "https://github.com/dmtrKovalenko/fff",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/christoomey/vim-tmux-navigator",
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/b0o/SchemaStore.nvim",
  "https://github.com/stevearc/conform.nvim",
})

-- Mason: installs LSP server/formatter binaries into stdpath("data")/mason/bin,
-- which setup() prepends to PATH, so the vim.lsp configs below resolve their
-- servers from Mason. Missing packages are installed asynchronously at startup
-- (also after a registry refresh, for a brand-new machine).
require("mason").setup({ PATH = "prepend" })

local function ensure_mason_packages()
  local ok, mr = pcall(require, "mason-registry")
  if not ok then
    return
  end
  local function install_missing()
    -- Registry names (binaries differ): json-lsp -> vscode-json-language-server,
    -- css-lsp -> vscode-css-language-server, astro-language-server -> astro-ls.
    -- prettierd/sqlfluff are formatter-only (used by Conform, below).
    for _, name in ipairs({
      "gopls",
      "json-lsp",
      "astro-language-server",
      "typescript-language-server",
      "css-lsp",
      "yaml-language-server",
      "taplo",
      "sqls",
      "prettierd",
      "sqlfluff",
    }) do
      local pkg_ok, pkg = pcall(mr.get_package, name)
      if pkg_ok and not pkg:is_installed() and not (pkg.is_installing and pkg:is_installing()) then
        pkg:install()
      end
    end
  end
  install_missing()
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      mr.refresh(function()
        install_missing()
      end)
    end,
  })
end
ensure_mason_packages()

-- Tell tmux when this pane is in insert mode (per-pane env var). tmux.conf
-- uses it to pass Ctrl+Space through to Neovim instead of treating it as
-- the prefix key while editing. No-op outside tmux.
vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave", "VimLeavePre" }, {
  callback = function(ev)
    local pane = vim.env.TMUX_PANE
    if not pane or pane == "" then
      return
    end
    local value = ev.event == "InsertEnter" and "1" or "0"
    vim.system({ "tmux", "set-environment", "-t", pane, "NVIM_INSERT", value }, { detach = true })
  end,
})

-- Icon provider used by oil.nvim and fff (both look for mini.icons)
require("mini.icons").setup()

require("oil").setup({
  view_options = {
    show_hidden = true,
  },
})

-- Tokyonight colours @keyword.import (package/import in Go) blue via Include,
-- while var/func are purple/magenta. Link it to @keyword for uniform keywords.
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    vim.api.nvim_set_hl(0, "@keyword.import", { link = "@keyword" })
  end,
})

vim.cmd.colorscheme("tokyonight-night")

-- Treesitter (built-in engine, vendored queries, script-built parsers) -------

-- Core get_lang() is identity for these; map filetypes to parser languages.
vim.treesitter.language.register("tsx", { "typescriptreact" })
vim.treesitter.language.register("bash", { "sh", "zsh" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("builtin_treesitter", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    -- language.add() returns nil (does not throw) when no parser is installed
    local added_ok, added = pcall(vim.treesitter.language.add, lang)
    if not lang or not added_ok or not added then
      return -- no parser installed: core syntax highlighting applies
    end
    if pcall(vim.treesitter.query.get, lang, "highlights") then
      pcall(vim.treesitter.start, ev.buf, lang)
    end
    if pcall(vim.treesitter.query.get, lang, "folds") then
      -- foldmethod/foldexpr are window-local: resolve the window showing ev.buf
      local win = vim.fn.bufwinid(ev.buf)
      if win ~= -1 then
        vim.api.nvim_set_option_value("foldmethod", "expr", { win = win })
        vim.api.nvim_set_option_value("foldexpr", "v:lua.vim.treesitter.foldexpr()", { win = win })
      end
    end
  end,
})

-- Diagnostics -----------------------------------------------------------------

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = {
    spacing = 4,
    source = "if_many",
    prefix = "●",
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "●",
      [vim.diagnostic.severity.WARN] = "●",
      [vim.diagnostic.severity.INFO] = "●",
      [vim.diagnostic.severity.HINT] = "●",
    },
  },
})

-- LSP: gopls -------------------------------------------------------------------
-- Servers below resolve their binaries from Mason (see ensure_mason_packages).

vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gosum", "gowork" },
  root_markers = { "go.work", "go.mod", ".git" },
  settings = {
    gopls = {
      -- Stricter formatting (gopls applies gofumpt in buf.format)
      gofumpt = true,
      -- Extra checks beyond the compiler: nilness, unused params/writes, any
      analyses = {
        nilness = true,
        unusedparams = true,
        unusedwrite = true,
        useany = true,
      },
      staticcheck = true,
      -- Complete identifiers from unimported packages (adds import on accept)
      completeUnimported = true,
      -- Snippet placeholders in function completions stay off (personal override,
      -- previously set in lua/plugins/go.lua)
      usePlaceholders = false,
      -- Inlay hints (displayed because LspAttach enables them for the buffer)
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
      -- Codelenses are available on demand via <leader>cc (not auto-displayed)
      codelenses = {
        gc_details = false,
        generate = true,
        regenerate_cgo = true,
        run_govulncheck = true,
        test = true,
        tidy = true,
        upgrade_dependency = true,
        vendor = true,
      },
      directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
    },
  },
})
vim.lsp.enable("gopls")

-- JSON: vscode-json-language-server (installed by Mason, see above).
-- SchemaStore's catalog (b0o/SchemaStore.nvim, data only) is injected into
-- settings: it powers $schema enum completions and fileMatch schema
-- associations (package.json, tsconfig.json, …). schemaStore.enable/url
-- additionally lets the server fetch the live catalog itself.
vim.lsp.config("jsonls", {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
  root_dir = function(bufnr, on_dir)
    local file = vim.api.nvim_buf_get_name(bufnr)
    if file == "" then
      on_dir(vim.fn.getcwd())
    else
      on_dir(vim.fs.root(file, { ".git", "package.json" }) or vim.fn.fnamemodify(file, ":h"))
    end
  end,
  init_options = { provideFormatter = true },
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      format = { enable = true },
      validate = { enable = true },
      schemaStore = {
        enable = true,
        url = "https://www.schemastore.org/api/json/catalog.json",
      },
    },
  },
})
vim.lsp.enable("jsonls")

-- Web stack: TypeScript/JavaScript (ts_ls), Astro, CSS (cssls). All binaries
-- come from Mason (see ensure_mason_packages above).
vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact" },
  root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
})
vim.lsp.enable("ts_ls")

vim.lsp.config("astro", {
  cmd = { "astro-ls", "--stdio" },
  filetypes = { "astro" },
  root_markers = { "astro.config.*", "package.json", ".git" },
  -- astro-ls refuses to initialize without a tsdk; point it at the TypeScript
  -- library bundled with Mason's typescript-language-server so it also works
  -- in projects without their own typescript dependency.
  init_options = {
    typescript = {
      tsdk = vim.fn.stdpath("data")
        .. "/mason/packages/typescript-language-server/node_modules/typescript/lib",
    },
  },
})
vim.lsp.enable("astro")

vim.lsp.config("cssls", {
  cmd = { "vscode-css-language-server", "--stdio" },
  filetypes = { "css", "scss", "less" },
  settings = {
    css = { validate = true },
    scss = { validate = true },
    less = { validate = true },
  },
})
vim.lsp.enable("cssls")

-- TOML (taplo, also the formatter) and YAML (yamlls + SchemaStore catalog,
-- like jsonls above).
vim.lsp.config("taplo", {
  cmd = { "taplo", "lsp", "stdio" },
  filetypes = { "toml" },
  root_markers = { "taplo.toml", ".git" },
})
vim.lsp.enable("taplo")

vim.lsp.config("yamlls", {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml" },
  root_markers = { ".git", "package.json" },
  settings = {
    yaml = {
      validate = true,
      hover = true,
      completion = true,
      format = { enable = true },
      schemaStore = {
        enable = true,
        url = "https://www.schemastore.org/api/json/catalog.json",
      },
    },
  },
})
vim.lsp.enable("yamlls")

-- SQL (sqls). It has no formatter — and no completions without a DB connection
-- in ~/.sqls/config.yml — so formatting goes through sqlfluff (Conform below).
vim.lsp.config("sqls", {
  cmd = { "sqls" },
  filetypes = { "sql" },
  root_markers = { ".git" },
})
vim.lsp.enable("sqls")

-- Formatting: Conform. prettierd (then prettier) for the web stack, taplo for
-- TOML, sqlfluff for SQL. Where no formatter is available (e.g. Astro, Go),
-- Conform falls back to LSP formatting. <leader>cf uses this; the Go
-- save-autocmd in LspAttach still formats via gopls directly.
local web_prettier = { "prettierd", "prettier", stop_after_first = true, lsp_format = "fallback" }
require("conform").setup({
  formatters_by_ft = {
    javascript = web_prettier,
    typescript = web_prettier,
    javascriptreact = web_prettier,
    typescriptreact = web_prettier,
    json = web_prettier,
    jsonc = web_prettier,
    css = web_prettier,
    scss = web_prettier,
    less = web_prettier,
    yaml = web_prettier,
    astro = { lsp_format = "prefer" },
    toml = { "taplo", lsp_format = "fallback" },
    sql = { "sqlfluff", lsp_format = "fallback" },
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end
    if client.server_capabilities.completionProvider then
      -- Builtin autotrigger only fires on the server's triggerCharacters
      -- (gopls: just "."), so typing an identifier never opened the menu.
      -- Extend with word characters so completion triggers on every keypress.
      local provider = client.server_capabilities.completionProvider
      local triggers = provider.triggerCharacters or {}
      local seen = {}
      for _, ch in ipairs(triggers) do
        seen[ch] = true
      end
      for ch in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
        if not seen[ch] then
          triggers[#triggers + 1] = ch
          seen[ch] = true
        end
      end
      provider.triggerCharacters = triggers
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
    if client.server_capabilities.inlayHintProvider then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
    if client.name == "gopls" then
      -- Organize imports, then format, on every save.
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = ev.buf,
        callback = function()
          local params = vim.lsp.util.make_range_params(nil, client.offset_encoding)
          params.context = { only = { "source.organizeImports" } }
          -- buf_request_sync returns {_client_id = {result = {actions}}}
          local result = vim.lsp.buf_request_sync(ev.buf, "textDocument/codeAction", params, 1000)
          for _, cres in pairs(result or {}) do
            for _, res in ipairs(cres.result or {}) do
              if res.edit then
                vim.lsp.util.apply_workspace_edit(res.edit, client.offset_encoding)
              end
            end
          end
          vim.lsp.buf.format({ async = false, bufnr = ev.buf })
        end,
      })
    end
  end,
})

-- Statusline (built-in) ---------------------------------------------------------

local mode_names = {
  n = "NORMAL",
  no = "NORMAL",
  i = "INSERT",
  ic = "INSERT",
  ix = "INSERT",
  v = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  c = "COMMAND",
  t = "TERMINAL",
  s = "SELECT",
  S = "S-LINE",
  ["\19"] = "S-BLOCK",
  R = "REPLACE",
  Rc = "REPLACE",
  Rv = "V-REPLACE",
}

_G.StatusLine = function()
  local mode = mode_names[vim.api.nvim_get_mode().mode] or "NORMAL"
  local file = vim.fn.expand("%:~:.")
  if file == "" then
    file = "[No Name]"
  end
  local modified = vim.bo.modified and " +" or ""
  local readonly = vim.bo.readonly and " [RO]" or ""

  local diag = ""
  local counts = vim.diagnostic.count(0)
  local err = counts[vim.diagnostic.severity.ERROR] or 0
  local warn = counts[vim.diagnostic.severity.WARN] or 0
  if err > 0 then
    diag = diag .. " E:" .. err
  end
  if warn > 0 then
    diag = diag .. " W:" .. warn
  end

  local ft = vim.bo.filetype ~= "" and (" " .. vim.bo.filetype) or ""
  local pos = string.format(" %d:%d/%d ", vim.fn.line("."), vim.fn.col("."), vim.fn.line("$"))

  return string.format(" %s │ %s%s%s %%= %s%s │%s", mode, file, modified, readonly, diag, ft, pos)
end
opt.statusline = "%!v:lua.StatusLine()"

-- Autocmds ---------------------------------------------------------------------

-- No auto-comment on new line (carried over from the previous config).
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("disable_comment_on_newline", { clear = true }),
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove({ "o" })
  end,
})

-- Keymaps ----------------------------------------------------------------------

local map = vim.keymap.set

-- Exit insert mode
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- File finding (fff) and exploring (oil)
map("n", "<leader><space>", function()
  require("fff").find_files()
end, { desc = "Find files (fff)" })
map("n", "<leader>/", function()
  require("fff").live_grep()
end, { desc = "Grep (fff)" })
map("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory (oil)" })
map("n", "<leader>e", "<CMD>Oil<CR>", { desc = "Open oil" })

-- Movement: wrapped lines move by screen line unless a count is given
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map("n", "n", "'Nn'[v:searchforward].'zv'", { desc = "Next search result", expr = true })
map("n", "N", "'nN'[v:searchforward].'zv'", { desc = "Previous search result", expr = true })

-- Windows (tmux navigation via vim-tmux-navigator plugin defaults: <C-hjkl>)
map("n", "<leader>-", "<C-W>s", { desc = "Split window below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split window right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete window", remap = true })
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Move lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move lines down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move lines up" })

-- Editing/saving niceties
map("x", "<", "<gv", { desc = "Indent left and reselect" })
map("x", ">", ">gv", { desc = "Indent right and reselect" })
map({ "i", "n", "s", "x" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })

-- Diagnostics / quickfix / location list
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
local function toggle_list(cmd, close_cmd)
  for _, win in ipairs(vim.fn.getwininfo()) do
    if win[cmd] == 1 then
      vim.cmd(close_cmd)
      return
    end
  end
  vim.cmd("botright " .. close_cmd:gsub("close", "open"))
end
map("n", "<leader>xq", function()
  toggle_list("quickfix", "cclose")
end, { desc = "Toggle quickfix list" })
map("n", "<leader>xl", function()
  local diag_win = false
  for _, win in ipairs(vim.fn.getwininfo()) do
    if win.loclist == 1 then
      diag_win = true
    end
  end
  if diag_win then
    vim.cmd.lclose()
  else
    vim.diagnostic.setloclist({ title = "Diagnostics" })
    vim.cmd.lopen()
  end
end, { desc = "Toggle diagnostics list" })
map("n", "[q", vim.cmd.cprev, { desc = "Previous quickfix item" })
map("n", "]q", vim.cmd.cnext, { desc = "Next quickfix item" })

-- TODO/FIXME jumps (highlighting comes from treesitter/core syntax)
local function todo_jump(dir)
  local flags = dir > 0 and "w" or "bw"
  if vim.fn.search([[\v(TODO|FIXME|XXX|NOTE):]], flags) == 0 then
    vim.notify("No more TODO/FIXME", vim.log.levels.INFO)
  else
    vim.cmd("norm! zvzz")
  end
end
map("n", "]t", function()
  todo_jump(1)
end, { desc = "Next TODO/FIXME" })
map("n", "[t", function()
  todo_jump(-1)
end, { desc = "Previous TODO/FIXME" })

-- Code (LSP): gd/grn/gra/grr/gri/grt/K are built-in defaults in 0.13
-- Formatting goes through Conform (prettierd/taplo/sqlfluff, LSP as fallback).
map("n", "<leader>cf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
map("n", "<leader>cc", vim.lsp.codelens.run, { desc = "Run codelens" })

-- Manual completion trigger: <C-Space> toggles the menu (<C-x><C-o> when no
-- LSP omnifunc is available, keyword completion as a last resort).
-- NOTE: Ctrl-Space is the tmux prefix on this machine, so inside tmux it
-- never reaches Neovim on first press (double-press sends the prefix);
-- <C-x><C-o> is the reliable manual trigger there.
local function manual_complete()
  if vim.fn.pumvisible() == 1 then
    return "<C-e>"
  elseif vim.bo.omnifunc ~= "" then
    return "<C-x><C-o>"
  end
  return "<C-x><C-n>"
end
map("i", "<C-Space>", manual_complete, { desc = "Show completions", expr = true })
map("i", "<C-@>", manual_complete, { desc = "Show completions", expr = true })
map("n", "<leader>uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

-- Terminal / lazygit
map("n", "<leader>ft", function()
  vim.cmd("botright 15split")
  vim.cmd.terminal()
  vim.cmd.startinsert()
end, { desc = "Terminal" })
map("n", "<leader>gg", function()
  vim.cmd("botright 15split")
  vim.cmd.terminal("lazygit")
  vim.cmd.startinsert()
end, { desc = "Lazygit" })

-- Inspection
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect pos" })
map("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
  vim.api.nvim_input("I")
end, { desc = "Inspect tree" })

-- No buffer navigation shortcuts: buffers-as-tabs removed on purpose.
-- [b/]b are Neovim core defaults applied after this file, hence VimEnter.
local function unmap(mode, lhs)
  if vim.fn.maparg(lhs, mode) ~= "" then
    vim.keymap.del(mode, lhs)
  end
end
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    unmap("n", "[b")
    unmap("n", "]b")
    unmap("n", "<S-h>")
    unmap("n", "<S-l>")
  end,
})
