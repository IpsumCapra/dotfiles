local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- barbar.lua
-- Move to previous/next
map('n', '<A-,>', '<Cmd>BufferPrevious<CR>', opts)
map('n', '<A-.>', '<Cmd>BufferNext<CR>', opts)
-- Re-order to previous/next
map('n', '<A-<>', '<Cmd>BufferMovePrevious<CR>', opts)
map('n', '<A->>', '<Cmd>BufferMoveNext<CR>', opts)
-- Goto buffer in position...
map('n', '<A-1>', '<Cmd>BufferGoto 1<CR>', opts)
map('n', '<A-2>', '<Cmd>BufferGoto 2<CR>', opts)
map('n', '<A-3>', '<Cmd>BufferGoto 3<CR>', opts)
map('n', '<A-4>', '<Cmd>BufferGoto 4<CR>', opts)
map('n', '<A-5>', '<Cmd>BufferGoto 5<CR>', opts)
map('n', '<A-6>', '<Cmd>BufferGoto 6<CR>', opts)
map('n', '<A-7>', '<Cmd>BufferGoto 7<CR>', opts)
map('n', '<A-8>', '<Cmd>BufferGoto 8<CR>', opts)
map('n', '<A-9>', '<Cmd>BufferGoto 9<CR>', opts)
map('n', '<A-0>', '<Cmd>BufferLast<CR>', opts)
-- Pin/unpin buffer
map('n', '<A-p>', '<Cmd>BufferPin<CR>', opts)
-- Close buffer
map('n', '<A-c>', '<Cmd>Bdelete<CR>', opts)
-- Magic buffer-picking mode
map('n', '<C-p>', '<Cmd>BufferPick<CR>', opts)
-- Sort automatically by...
map('n', '<Space>bb', '<Cmd>BufferOrderByBufferNumber<CR>', opts)
map('n', '<Space>bn', '<Cmd>BufferOrderByName<CR>', opts)
map('n', '<Space>bd', '<Cmd>BufferOrderByDirectory<CR>', opts)
map('n', '<Space>bl', '<Cmd>BufferOrderByLanguage<CR>', opts)
map('n', '<Space>bw', '<Cmd>BufferOrderByWindowNumber<CR>', opts)

-- nvim-tree.lua
map('n', '<C-b>', ':NvimTreeToggle<CR>', opts)

-- diffview.lua
vim.keymap.set('n', '<C-k>', function()
  if next(require('diffview.lib').views) == nil then
    local git_status = vim.b.gitsigns_status_dict
    if git_status then
      vim.cmd('DiffviewOpen')
    end
  else
    vim.cmd('DiffviewClose')
  end
end)

-- telescope.nvim
local builtin = require('telescope.builtin')
map('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
map('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
map('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
map('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
map('n', '<leader>fs', builtin.lsp_dynamic_workspace_symbols, { desc = 'Workspace symbols' })
map('n', '<leader>fr', builtin.lsp_references, { desc = 'Symbol references' })

-- nvim-cmp
local luasnip = require("luasnip")
map({ "s", "n" }, "<Tab>", function() luasnip.jump(1) end, opts)
map({ "s", "n" }, "<S-Tab>", function() luasnip.jump(-1) end, opts)

-- neotest
local run = require("neotest").run.run
map('n', '<leader>ts', "<Cmd>Neotest summary<CR>", opts)
map('n', '<leader>tr', function() run() end, opts)
map('n', '<leader>tf', function() run(vim.fn.expand("%")) end, opts)
map('n', '<leader>td', function() run({ strategy = "dap" }) end, opts)


-- nvim-dap(-ui)
map('n', '<F5>', function() require("dap").continue() end, opts)
map('n', '<F6>', function() require("dap").step_over() end, opts)
map('n', '<F7>', function() require("dap").step_into() end, opts)
map('n', '<F8>', function() require("dap").step_out() end, opts)

map('n', '<leader>db', function() require("dap").toggle_breakpoint() end, opts)
map('n', '<leader>dB', function() require("dap").set_breakpoint(vim.fn.input('Breakpoint condition: ')) end, opts)
map('n', '<leader>dl', function() require("dap").set_breakpoint(nil, nil, vim.fn.input('Logpoint message: ')) end, opts)

map('n', '<leader>dr', function() require("dap").repl_open() end, opts)
map('n', '<leader>dR', function() require("dap").repl_run_last() end, opts)

map('n', '<leader>dt', function() require("dapui").toggle() end, opts)

-- CodeCompanion
map('n', '<leader>cc', "<Cmd>CodeCompanionChat Toggle<CR>", opts)

-- Relative line numbers
local relative_number_group = vim.api.nvim_create_augroup("RelativeLineNumbers", {
  clear = true,
})

local relnum_enabled = false

local function relnum_enable(enable)
  local win = vim.api.nvim_get_current_win()

  -- Only affect windows with absolute line numbers enabled
  if relnum_enabled and vim.wo[win].number then
    vim.opt.relativenumber = enable
  else
    vim.opt.relativenumber = false
  end
end

local relnum_autocmd = function(events, enable)
  vim.api.nvim_create_autocmd(events, {
    group = relative_number_group,
    callback = function()
      relnum_enable(enable)
    end,
  })
end

relnum_autocmd({ "InsertEnter", "CmdlineEnter", "BufLeave", "WinLeave" }, false)

relnum_autocmd({ "InsertLeave", "CmdlineLeave" }, true)

relnum_autocmd({ "BufEnter", "WinEnter" },
  vim.api.nvim_get_mode().mode == "n"
)

-- Toggle context dependent relative numbers
map('n', '<leader>rt', function()
  relnum_enabled = not relnum_enabled

  relnum_enable(relnum_enabled)
end, opts)
