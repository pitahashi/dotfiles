vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.confirm = true
vim.opt.termguicolors = true
vim.opt.updatetime = 250
vim.opt.winborder = "rounded"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes:1"
vim.opt.scrolloff = 10
vim.opt.swapfile = false
vim.opt.undofile = true
vim.opt.clipboard = "unnamedplus"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.shortmess:append("I")
vim.opt.fillchars:append({ lastline = " " })
vim.opt.completeopt = {
  "menuone",
  "noselect",
}
vim.cmd.colorscheme("catppuccin")

local map = vim.keymap.set
map("i", "jj", "<Esc>")
-- ------------------------------------------
-- Diagnostics
-- ------------------------------------------

vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
  },
})

vim.api.nvim_set_hl(0, "FloatBorder", {
  fg = "#ffffff",
  bg = "NONE",
})

map("n", "[d", vim.diagnostic.goto_prev)
map("n", "]d", vim.diagnostic.goto_next)
map("n", "<leader>d", vim.diagnostic.open_float)
map("n", "<leader>dl", vim.diagnostic.setloclist)

-- ------------------------------------------
-- LSP
-- ------------------------------------------

-- Native LSP configurations.
-- Definitions are stored in ~/.config/nvim/lsp/

vim.lsp.enable({
  "ts_ls",
  "gopls",
  "html",
  "cssls",
  "lua_ls"
})

-- ------------------------------------------
-- LSP keymaps and completion
-- ------------------------------------------

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local buf = ev.buf

    local function bufmap(lhs, rhs, desc)
      map("n", lhs, rhs, {
        buffer = buf,
        desc = desc,
      })
    end

    bufmap("gd", vim.lsp.buf.definition, "Go to definition")
    bufmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    bufmap("gr", vim.lsp.buf.references, "References")
    bufmap("gi", vim.lsp.buf.implementation, "Implementation")
    bufmap("<leader>rn", vim.lsp.buf.rename, "Rename")
    bufmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    bufmap("K", function()
      vim.lsp.buf.hover({
        border = "rounded"
      })
    end, "Hover documentation")

    -- Native LSP completion
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(
        true,
        client.id,
        buf,
        { autotrigger = true }
      )
    end
  end,
})

-- ------------------------------------------
-- Format on save
-- ------------------------------------------

vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(ev)
    local clients = vim.lsp.get_clients({
      bufnr = ev.buf,
    })

    local has_formatter = false

    for _, client in ipairs(clients) do
      if client:supports_method("textDocument/formatting") then
        has_formatter = true
        break
      end
    end

    if has_formatter then
      vim.lsp.buf.format({
        bufnr = ev.buf,
        timeout_ms = 3000,
      })
    end

    if ft == "lua" then
      local filename = vim.api.nvim_buf_get_name(buf)
      local content = table.concat(
        vim.api.nvim_buf_get_lines(buf, 0, -1, false),
        "\n"
      ) .. "\n"

      local result = vim.system({
        "stylua",
        "--stdin-filepath",
        filename,
        "-",
      }, {
        stdin = content,
        text = true,
      }):wait()

      if result.code == 0 then
        local formatted = vim.split(
          result.stdout,
          "\n",
          { plain = true }
        )

        if formatted[#formatted] == "" then
          table.remove(formatted)
        end

        vim.api.nvim_buf_set_lines(
          buf, 0, -1, false, formatted
        )
      else
        vim.notify(
          result.stderr or "StyLua failed",
          vim.log.levels.ERROR
        )
      end

      return
    end
  end,
})

-- ------------------------------------------
-- Terminal
-- ------------------------------------------

map("n", "<leader>t", "<cmd>terminal<CR>")
map("t", "<Esc><Esc>", "<C-\\><C-n>")

-- ------------------------------------------
-- Filetype settings
-- ------------------------------------------

vim.filetype.add({
  extension = {
    tsx = "typescriptreact",
    jsx = "javascriptreact",
    gohtml = "gohtmltmpl",
  },
})
