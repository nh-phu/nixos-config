vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.termguicolors = true
vim.opt.mouse = "a"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.showmode = true
vim.opt.signcolumn = "yes"
vim.opt.inccommand = "split"
vim.opt.winborder = "rounded"
vim.opt.breakindent = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.wrap = false
vim.opt.scrolloff = 1
vim.opt.sidescrolloff = 5
vim.opt.swapfile = false
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"
vim.opt.incsearch = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = false
vim.opt.undofile = true
vim.opt.colorcolumn = "80"
-- vim.opt.clipboard = "unnamedplus" -- system clipboard

-- Highlight on yank
vim.api.nvim_create_autocmd({"TextYankPost", "TextPutPost"}, {
  callback = function()
    vim.hl.hl_op {
      highgroup = "Visual",
      timeout = 300,
    }
  end,
})

require("vim._core.ui2").enable {}
vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")
vim.cmd.packadd("cfilter")
vim.keymap.set("n", "<leader>u", require("undotree").open, { desc = "Undo tree" })
vim.keymap.set("n", "<leader>pu", ":packupdate<CR>", { desc = "Update packages" })
vim.keymap.set("n", "<leader>pe", ":packupdate ++offline<CR>", { desc = "Inspect packages" })
vim.keymap.set(
  "n",
  "<leader>pc",
  ":packdel ++all<cr>",
  { desc = "Clean up inactive packages" }
)
vim.keymap.set("n", "<A-l>", function()
  local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  vim.cmd("nohlsearch")
  vim.cmd("diffupdate")
  vim.cmd("syntax sync fromstart")
  vim.cmd("redraw")
end)
vim.keymap.set("v", ">", ">gv")
vim.keymap.set("v", "<", "<gv")
vim.keymap.set({ "i", "n", "v" }, "<C-Tab>", "<cmd>b#<cr>", { silent = true })
vim.keymap.set({ "n", "v", "t" }, "<C-h>", "<C-\\><C-n><C-w>h")
vim.keymap.set({ "n", "v", "t" }, "<C-j>", "<C-\\><C-n><C-w>j")
vim.keymap.set({ "n", "v", "t" }, "<C-k>", "<C-\\><C-n><C-w>k")
vim.keymap.set({ "n", "v", "t" }, "<C-l>", "<C-\\><C-n><C-w>l")

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "text", "markdown", "tex" },
  callback = function()
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.colorcolumn = ""
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us,fr"
  end,
})

local hooks = function(ev)
  local name, kind = ev.data.spec.name, ev.data.kind
  if kind == "install" or kind == "update" then
    if name == "telescope-fzf-native.nvim" then
      vim.system({ "make" }, { cwd = ev.data.path }):wait()
    end
    if name == "nvim-treesitter" then
      if not ev.data.active then
        vim.pack.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
    if name == "LuaSnip" then
      vim.system({ "make", "install_jsregexp" }, { cwd = ev.data.path }):wait()
    end
  end
end
vim.api.nvim_create_autocmd("PackChanged", { callback = hooks })
vim.pack.add {
  { src = "https://github.com/navarasu/onedark.nvim" },

  { src = "https://github.com/lewis6991/gitsigns.nvim" },
  { src = "https://github.com/NeogitOrg/neogit" },
  { src = "https://github.com/sindrets/diffview.nvim" }, -- dependency

  { src = "https://github.com/nvim-telescope/telescope.nvim" },
  { src = "https://github.com/BurntSushi/ripgrep" },                       -- dependency
  { src = "https://github.com/nvim-telescope/telescope-fzf-native.nvim" }, -- dependency
  { src = "https://github.com/nvim-telescope/telescope-ui-select.nvim" },  -- dependency

  { src = "https://github.com/nvim-tree/nvim-web-devicons" }, -- dependency
  { src = "https://github.com/stevearc/oil.nvim" },
  -- { src = "https://github.com/nvim-lualine/lualine.nvim" },
  { src = "https://github.com/folke/which-key.nvim" },
  { src = "https://github.com/nvimtools/none-ls.nvim" },
  { src = "https://github.com/nvim-lua/plenary.nvim" }, -- dependency
  { src = "https://github.com/j-hui/fidget.nvim"},
  { src = "https://github.com/tpope/vim-sleuth" },
  { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
  { src = "https://github.com/HakonHarnes/img-clip.nvim" },
  { src = "https://github.com/3rd/image.nvim" },

  { src = "https://github.com/lervag/vimtex" },
  { src = "https://github.com/micangl/cmp-vimtex" },

  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
  },
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/mason-org/mason-lspconfig.nvim" },
  { src = "https://github.com/mrcjkb/rustaceanvim",            version = vim.version.range("^9") },
  { src = "https://github.com/saecki/crates.nvim" },

  { src = "https://github.com/zbirenbaum/copilot.lua" },
  { src = "https://github.com/copilotlsp-nvim/copilot-lsp" },
  { src = "https://github.com/zbirenbaum/copilot-cmp" },
  {
    src = "https://www.github.com/olimorris/codecompanion.nvim",
    version = vim.version.range("^19.0.0")
  },

  -- java stack
  {
    src = 'https://github.com/JavaHello/spring-boot.nvim',
    version = '218c0c26c14d99feca778e4d13f5ec3e8b1b60f0',
  },
  { src = 'https://github.com/MunifTanjim/nui.nvim' },
  { src = 'https://github.com/nvim-java/nvim-java' },

  { src = "https://github.com/hrsh7th/nvim-cmp" },
  { src = "https://github.com/hrsh7th/cmp-nvim-lsp" },
  { src = "https://github.com/hrsh7th/cmp-nvim-lua" },
  { src = "https://github.com/hrsh7th/cmp-buffer" },
  { src = "https://github.com/hrsh7th/cmp-path" },
  { src = "https://github.com/honza/vim-snippets" },
  { src = "https://github.com/saadparwaiz1/cmp_luasnip" },
  { src = "https://github.com/L3MON4D3/LuaSnip" },

  { src = "https://github.com/mfussenegger/nvim-dap" },
  { src = "https://github.com/mfussenegger/nvim-dap-python" },
  { src = "https://github.com/rcarriga/nvim-dap-ui" },
  { src = "https://github.com/theHamsta/nvim-dap-virtual-text" },
  { src = "https://github.com/nvim-neotest/nvim-nio" }, -- dependency
}

require("onedark").load()
require("fidget").setup()
require("java").setup()
require('image').setup()
require('img-clip').setup({
  filetypes = {
    codecompanion = {
      promt_for_file_name = false,
      template = "[Image]($FILEPATH)",
      use_absolute_path = true,
    }
  },
})
require("render-markdown").setup({
  file_types = { "markdown", "codecompanion" },
})
local null_ls = require("null-ls")
null_ls.setup {
  sources = {
    null_ls.builtins.formatting.stylua,
    null_ls.builtins.diagnostics.codespell,
  },
}
vim.keymap.set("n", "<leader>g", "<cmd>Neogit<cr>", { desc = "Open Neogit UI" })
vim.keymap.set("n", "<leader>xX", function()
  vim.diagnostic.setqflist()
end, { desc = "Project Diagnostics (Quickfix)" })
vim.keymap.set("n", "<leader>xx", function()
  vim.diagnostic.setloclist()
end, { desc = "Buffer Diagnostics (Loclist)" })

require("crates").setup()
require("oil").setup {
  default_file_explorer = true,
  columns = {
    "permissions",
    "size",
    "mtime",
  },
  delete_to_trash = true,
  view_options = {
    show_hidden = true,
  },
  watch_for_changes = true,
}
local wk = require("which-key")
wk.setup {
  delay = 300,
  preset = "helix",
  plugins = {
    spelling = {
      enabled = true,
      suggestions = 20,
    },
  },
}
wk.add {
  { "<leader>f", group = "File" },
  { "<leader>x", group = "Trouble" },
  { "<leader>w", group = "Workspace" },
  { "<leader>l", group = "LSP" },
  { "<leader>p", group = "Packages" },
  { "<leader>d", group = "Debug" },
  {
    "<leader>?",
    function()
      require("which-key").show { global = false }
    end,
    desc = "Buffer Local Keymaps (which-key)",
  },
}

require("copilot").setup {
  panel = {
    enabled = false,
  },
  suggestion = {
    enabled = false,
  },
  filetypes = {
    c = true,
    cpp = true,
    python = true,
    lua = true,
    rust = true,
    java = true,
    ["*"] = false,
  },
}
require("copilot_cmp").setup()
require("codecompanion").setup()
vim.keymap.set({ "n", "v" }, "<leader>a", "<cmd>CodeCompanionActions<cr>", { noremap = true, silent = true })
vim.keymap.set({ "n", "v" }, "<LocalLeader>a", "<cmd>CodeCompanionChat Toggle<cr>", { noremap = true, silent = true })
vim.keymap.set("v", "ga", "<cmd>CodeCompanionChat Add<cr>", { noremap = true, silent = true })
-- Expand 'cc' into 'CodeCompanion' in the command line
vim.cmd([[cab cc CodeCompanion]])

require("gitsigns").setup {
  on_attach = function(bufnr)
    local gitsigns = require("gitsigns")

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal { "]c", bang = true }
      else
        gitsigns.nav_hunk("next")
      end
    end, { desc = "Next git hunk" })

    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal { "[c", bang = true }
      else
        gitsigns.nav_hunk("prev")
      end
    end, { desc = "Previous git hunk" })
  end,
}
vim.keymap.set("n", "<leader>e", "<CMD>Oil<CR>", { desc = "Open parent directory" })
require("nvim-treesitter").setup {
  install_dir = vim.fn.stdpath("data") .. "/site",
}
-- latex
vim.g.vimtex_view_method = "zathura"

local languages = {
  "bash",
  "c",
  "cpp",
  "html",
  "java",
  "kdl",
  "go",
  "diff",
  "latex",
  "lua",
  "luadoc",
  "luap",
  "markdown",
  "nix",
  "python",
  "regex",
  "rust",
  "toml",
  "typescript",
  "tsx",
  "vim",
  "vimdoc",
  "yaml",
}
require("nvim-treesitter").install(languages)
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local buf = args.buf
    local filetype = args.match
    local lang = vim.treesitter.language.get_lang(filetype) or filetype
    if not vim.treesitter.language.get_lang(lang) then
      return
    end

    if vim.list_contains({ "blueprint", "kdl", "vala" }, lang) then
      vim.treesitter.start(buf, lang)
    end
  end,
})

local telescope = require("telescope")
local telescope_builtin = require("telescope.builtin")
telescope.setup()
telescope.load_extension("fzf")
telescope.load_extension("ui-select")

-- File navigation
vim.keymap.set("n", "<leader>ff", telescope_builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fb", telescope_builtin.buffers, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>fg", telescope_builtin.live_grep, { desc = "Live Grep" })

-- Search
vim.keymap.set("n", "<leader>fw", telescope_builtin.grep_string, { desc = "Find word under cursor" })
vim.keymap.set("n", "<leader>fh", telescope_builtin.help_tags, { desc = "Help tags" })

-- LSP
vim.keymap.set("n", "<leader>lr", telescope_builtin.lsp_references, { desc = "LSP references" })
vim.keymap.set("n", "<leader>ld", telescope_builtin.lsp_definitions, { desc = "LSP definitions" })
vim.keymap.set("n", "<leader>lD", telescope_builtin.diagnostics, { desc = "diagnostics" })
vim.keymap.set("n", "<leader>lt", telescope_builtin.lsp_type_definitions, { desc = "LSP type definitions" })
vim.keymap.set("n", "<leader>ls", telescope_builtin.lsp_document_symbols, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>lw", telescope_builtin.lsp_workspace_symbols, { desc = "Workspace symbols" })

-- Utility
vim.keymap.set("n", "<leader>fc", telescope_builtin.commands, { desc = "Commands" })
vim.keymap.set("n", "<leader>fk", telescope_builtin.keymaps, { desc = "Keymaps" })

vim.lsp.config["lua_ls"] = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      runtime = {
        version = "LuaJIT",
      },
    },
  },
}
vim.lsp.config["ruff"] = {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
vim.lsp.config("nixd", {
  cmd = {"nixd"},
  filetypes = {"nix"},
  root_markers = {"flake.nix", ".git"},
})
vim.lsp.enable {"clangd", "lua_ls", "bashls", "ty", "ruff", "yamlls", "texlab", "gopls", "jdtls", "ts_ls", "nixd"}
require("mason").setup()
require("mason-lspconfig").setup({
  automatic_enable = {
    exclude = {
      "rust_analyzer",
    },
  },
})
local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", {
  capabilities = capabilities,
})
local cmp = require("cmp")
local luasnip = require("luasnip")
cmp.setup {
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert {
    ["<C-u>"] = cmp.mapping.scroll_docs(-4),
    ["<C-d>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.abort(),
    ["<C-f>"] = cmp.mapping.confirm {
      behavior = cmp.ConfirmBehavior.Replace,
      select = false,
    },
  },
  sources = {
    { name = "copilot" },
    { name = "vimtex" },
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
    { name = "nvim_lua" },
    { name = "crates" },
  },
}

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    local opts = { buffer = ev.buf }
    vim.keymap.set('n', '<leader>li', telescope_builtin.lsp_implementations, opts)
    vim.keymap.set("n", "<leader>lk", vim.lsp.buf.document_highlight, { buffer = ev.buf, desc = "Document highlight" })
    vim.keymap.set(
      "n",
      "<leader>wa",
      vim.lsp.buf.add_workspace_folder,
      { buffer = ev.buf, desc = "Add workspace folder" }
    )
    vim.keymap.set(
      "n",
      "<leader>wr",
      vim.lsp.buf.remove_workspace_folder,
      { buffer = ev.buf, desc = "Remove workspace folder" }
    )
    vim.keymap.set("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, { buffer = ev.buf, desc = "List workspace folders" })
    vim.keymap.set("n", "gy", telescope_builtin.lsp_type_definitions, { buffer = ev.buf, desc = "Type Definition" })
    vim.keymap.set(
      "n",
      "<leader>ls",
      telescope_builtin.lsp_document_symbols,
      { buffer = ev.buf, desc = "Document Symbols" }
    )
    vim.keymap.set(
      "n",
      "<leader>lS",
      telescope_builtin.lsp_dynamic_workspace_symbols,
      { buffer = ev.buf, desc = "Workspace Symbols" }
    )
    vim.keymap.set({ "n", "v" }, "<leader>lf", function()
      vim.lsp.buf.format { async = true }
    end, { buffer = ev.buf, desc = "Format" })
    vim.keymap.set("n", "<leader>i", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
    end, { buffer = ev.buf, desc = "Toggle inlay hint" })
  end,
})

-- Snippets
luasnip.setup {
  -- Live-update parts of the snippet when typing
  update_events = { "TextChanged", "TextChangedI" },
  -- Visual selection expansion support
  store_selection_keys = "<Tab>",
}
require("luasnip.loaders.from_snipmate").lazy_load()
require("luasnip.loaders.from_lua").lazy_load()

vim.keymap.set("i", "<Tab>", function()
  -- Try to expand or jump, or fall back to tab
  if luasnip.expand_or_locally_jumpable() then
    luasnip.expand_or_jump()
  else
    vim.cmd('call feedkeys("\\<Tab>", "n")')
  end
end)
vim.keymap.set("s", "<Tab>", luasnip.expand_or_jump)
vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
  luasnip.jump(-1)
end)
vim.keymap.set({ "i", "s" }, "<C-e>", function()
  if luasnip.choice_active() then
    luasnip.change_choice(1)
  end
end)

vim.api.nvim_create_autocmd("CursorMoved", {
  callback = function()
    vim.lsp.buf.clear_references()
  end,
})

vim.diagnostic.config {
  virtual_lines = false,
  virtual_text = true,
}

-- Rust LSP
local ra_settings = {
  ["rust-analyzer"] = {
    check = { command = "clippy" },
    rustfmt = { overrideCommand = { "rustfmt", "+nightly", "--edition=2021" } },
    diagnostics = { disabled = { "inactive-code" } },
    completion = {
      snippets = {
        custom = {
          ["if let Err(err) ="] = {
            postfix = "ile",
            body = {
              "if let Err(err) = ${receiver} {",
              '\twarn!("error $0: {err:?}");',
              "}",
            },
          },
          ["let Some(x) else"] = {
            postfix = "lse",
            body = {
              "let Some($0) = ${receiver} else {",
              "\treturn",
              "};",
            },
          },
          ["match Some, None"] = {
            postfix = "msn",
            body = {
              "match ${receiver} {",
              "\tSome($1) => {",
              "\t\t$2",
              "\t}",
              "\tNone => {",
              "\t\t$3",
              "\t}",
              "}",
            },
          },
          ["match Ok, Err"] = {
            postfix = "moe",
            body = {
              "match ${receiver} {",
              "\tOk($1) => {",
              "\t\t$2",
              "\t}",
              "\tErr(err) => {",
              '\t\twarn!("error $3: {err:?}");',
              "\t}",
              "}",
            },
          },
          ["info_span scope"] = {
            postfix = "iss",
            body = {
              'info_span!("$0").in_scope(|| ${receiver})',
            },
          },
        },
      },
    },
  },
}

-- Configuring Rustaceanvim through vim.lsp.config breaks r-a in dependency source.
vim.g.rustaceanvim = {
  server = {
    default_settings = ra_settings,
  },
}

-- This is for plain nvim-lspconfig, without Rustaceanvim.
-- It's unused because we disable mason/nvim-lspconfig r-a activation
-- when using Rustaceanvim, but it's helpful to have it here for testing.
vim.lsp.config("rust_analyzer", {
  settings = ra_settings,
})

local dap = require("dap")
local ui = require("dapui")
require("dapui").setup()
require("dap-python").setup("python3")
require("nvim-dap-virtual-text").setup()

local elixir_ls_debugger = vim.fn.exepath("elixir-ls-debugger")
if elixir_ls_debugger ~= "" then
  dap.adapters.mix_task = {
    type = "executable",
    command = elixir_ls_debugger,
  }

  dap.configurations.elixir = {
    {
      type = "mix_task",
      name = "phoenix server",
      task = "phx.server",
      request = "launch",
      projectDir = "${workspaceFolder}",
      exitAfterTaskReturns = false,
      debugAutoInterpretAllModules = false,
    },
  }
end

dap.adapters.gdb = {
  type = "executable",
  command = "gdb",
  args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
}
dap.configurations.cpp = {
  {
    name = "Launch",
    type = "gdb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    args = {}, -- provide arguments if needed
    cwd = "${workspaceFolder}",
    stopAtBeginningOfMainSubprogram = false,
  },
  {
    name = "Select and attach to process",
    type = "gdb",
    request = "attach",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    pid = function()
      local name = vim.fn.input("Executable name (filter): ")
      return require("dap.utils").pick_process { filter = name }
    end,
    cwd = "${workspaceFolder}",
  },
  {
    name = "Attach to gdbserver :1234",
    type = "gdb",
    request = "attach",
    target = "localhost:1234",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
  },
}

-- rust debug
dap.adapters.codelldb = {
  type = "executable",
  command = "codelldb",
}
dap.configurations.rust = {
  {
    name = "Launch file",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
  },
}
dap.configurations.c = dap.configurations.cpp

vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<Leader>dB", function()
  require("dap").set_breakpoint()
end, { desc = "Set breakpoint with condition" })
vim.keymap.set("n", "<leader>dt", dap.run_to_cursor, { desc = "Run to cursor" })

vim.keymap.set("n", "<leader>?", function()
  require("dapui").eval(nil, { enter = true })
end, { desc = "Eval expression under cursor" })
vim.keymap.set({ "n", "v" }, "<Leader>dh", function()
  require("dap.ui.widgets").hover()
end, { desc = "Debug: Hover" })
vim.keymap.set({ "n", "v" }, "<Leader>dp", function()
  require("dap.ui.widgets").preview()
end, { desc = "Debug: Preview" })
vim.keymap.set("n", "<Leader>df", function()
  local widgets = require("dap.ui.widgets")
  widgets.centered_float(widgets.frames)
end, { desc = "Debug: Frames" })
vim.keymap.set("n", "<Leader>ds", function()
  local widgets = require("dap.ui.widgets")
  widgets.centered_float(widgets.scopes)
end, { desc = "Debug: Scopes" })

vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Continue" })
vim.keymap.set("n", "<F6>", dap.pause, { desc = "Debug: Pause" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step into" })
vim.keymap.set("n", "<F23>", dap.step_out, { desc = "Debug: Step out" })
vim.keymap.set("n", "<F12>", dap.step_back, { desc = "Debug: Step back" })
vim.keymap.set("n", "<F41>", dap.restart, { desc = "Debug: Restart" })
vim.keymap.set("n", "<F17>", dap.terminate, { desc = "Debug: Stop" })

dap.listeners.before.attach.dapui_config = function()
  ui.open()
end
dap.listeners.before.launch.dapui_config = function()
  ui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
  ui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
  ui.close()
end
