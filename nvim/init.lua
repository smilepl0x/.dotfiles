-- Set <space> as the leader key
-- See `:h mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '

-- OPTIONS
--
-- See `:h vim.o`
-- NOTE: You can change these options as you wish!
-- For more options, you can see `:h option-list`
-- To see documentation for an option, you can use `:h 'optionname'`, for example `:h 'number'`
-- (Note the single quotes)

vim.o.number = true -- Show line numbers in a column.

-- Show line numbers relative to where the cursor is.
-- Affects the 'number' option above, see `:h number_relativenumber`.
vim.o.relativenumber = true

-- Autocomplete pop up
vim.opt.completeopt = { "menuone", "noselect", "popup" }

-- Sync clipboard between OS and Neovim. Schedule the setting after `UIEnter` because it can
-- increase startup-time. Remove this option if you want your OS clipboard to remain independent.
-- See `:h 'clipboard'`
vim.api.nvim_create_autocmd('UIEnter', {
	callback = function()
		vim.o.clipboard = 'unnamedplus'
	end,
})

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.cursorline = true -- Highlight the line where the cursor is on.
vim.o.scrolloff = 10    -- Keep this many screen lines above/below the cursor.
vim.o.list = true       -- Show <tab> and trailing spaces.

-- If performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s). See `:h 'confirm'`
vim.o.confirm = true

-- Diagnostics
vim.diagnostic.config({ virtual_lines = true })
-- KEYMAPS
--
-- See `:h vim.keymap.set()`, `:h mapping`, `:h keycodes`

-- Use <Esc> to exit terminal mode
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')

-- Map <A-j>, <A-k>, <A-h>, <A-l> to navigate between windows in any modes
vim.keymap.set({ 't', 'i' }, '<A-h>', '<C-\\><C-n><C-w>h')
vim.keymap.set({ 't', 'i' }, '<A-j>', '<C-\\><C-n><C-w>j')
vim.keymap.set({ 't', 'i' }, '<A-k>', '<C-\\><C-n><C-w>k')
vim.keymap.set({ 't', 'i' }, '<A-l>', '<C-\\><C-n><C-w>l')
vim.keymap.set({ 'n' }, '<A-h>', '<C-w>h')
vim.keymap.set({ 'n' }, '<A-j>', '<C-w>j')
vim.keymap.set({ 'n' }, '<A-k>', '<C-w>k')
vim.keymap.set({ 'n' }, '<A-l>', '<C-w>l')

-- Double-tap space to open file fuzzy finder
vim.keymap.set('n', '<Leader><Leader>', ':Fz files<CR>', { noremap = true, desc = 'Fuzzy file search' })

-- Leader + E to open file explorer
vim.keymap.set('n', '<Leader>O', ':Oil<CR>', { noremap = true, desc = 'Open file explorer' })

-- Git blame: current line in a popup, or the whole file
vim.keymap.set('n', '<Leader>b', ':Gitsigns blame_line<CR>', { noremap = true, desc = 'Blame line under cursor' })
vim.keymap.set('n', '<Leader>B', ':Gitsigns blame<CR>', { noremap = true, desc = 'Full-window blame' })

-- AUTOCOMMANDS (EVENT HANDLERS)
--
-- See `:h lua-guide-autocommands`, `:h autocmd`, `:h nvim_create_autocmd()`

-- Highlight when yanking (copying) text.
-- Try it with `yap` in normal mode. See `:h vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
	desc = 'Highlight when yanking (copying) text',
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Treesitter highlighting. Without this neovim falls back to legacy regex
-- syntax files, which colour far less (keywords like if/const/import stay
-- plain). Parsers live in ~/.local/share/nvim/site/parser/. The registers
-- map filetypes onto the language names those parser files provide.
vim.treesitter.language.register('tsx', 'typescriptreact')
vim.treesitter.language.register('javascript', 'javascriptreact')
-- No scss grammar ships with the css one; tree-sitter-scss provides it.
vim.treesitter.language.register('scss', 'scss')
vim.api.nvim_create_autocmd('FileType', {
	pattern = {
		'bash', 'c', 'diff', 'html', 'javascript', 'javascriptreact',
		'typescript', 'typescriptreact', 'json', 'json5', 'kotlin', 'lua',
		'markdown', 'python', 'toml', 'vim', 'xml', 'yaml', 'css', 'scss',
	},
	callback = function()
		pcall(vim.treesitter.start)
	end,
})

-- USER COMMANDS: DEFINE CUSTOM COMMANDS
--
-- See `:h nvim_create_user_command()` and `:h user-commands`

-- Create a command `:GitBlameLine` that print the git blame for the current line
vim.api.nvim_create_user_command('GitBlameLine', function()
	local line_number = vim.fn.line('.') -- Get the current line number. See `:h line()`
	local filename = vim.api.nvim_buf_get_name(0)
	print(vim.system({ 'git', 'blame', '-L', line_number .. ',+1', filename }):wait().stdout)
end, { desc = 'Print the git blame for the current line' })

-- PLUGINS
--
-- See `:h :packadd`, `:h vim.pack`

-- Add the "nohlsearch" package to automatically disable search highlighting after
-- 'updatetime' and when going to insert mode.
vim.cmd('packadd! nohlsearch')

-- Install third-party plugins via "vim.pack.add()".
vim.pack.add({
	-- Quickstart configs for LSP
	'https://github.com/neovim/nvim-lspconfig',
	-- Fuzzy picker
	'https://github.com/ibhagwan/fzf-lua',
	-- Autocompletion
	'https://github.com/nvim-mini/mini.completion',
	-- Enhanced quickfix/loclist
	'https://github.com/stevearc/quicker.nvim',
	-- Git integration
	'https://github.com/lewis6991/gitsigns.nvim',
	-- Formatting
	'https://github.com/stevearc/conform.nvim',
	-- File explorer
	'https://github.com/stevearc/oil.nvim',
	-- Dark, muted colorscheme
	'https://github.com/rebelot/kanagawa.nvim',
	-- Java tools (remove later?)
	{
		src = 'https://github.com/JavaHello/spring-boot.nvim',
		version = '218c0c26c14d99feca778e4d13f5ec3e8b1b60f0',
	},
	'https://github.com/MunifTanjim/nui.nvim',
	'https://github.com/mfussenegger/nvim-dap',
	'https://github.com/nvim-java/nvim-java'
})


require('fzf-lua').setup { fzf_colors = true }
require('mini.completion').setup {}
require('quicker').setup {}
require('gitsigns').setup {}
require('conform').setup {
	formatters_by_ft = {
		javascript = { 'prettierd' },
		markdown = { 'prettierd' },
		kotlin = { 'ktlint' }
	},
	format_on_save = {
		timeout_ms = 1000,
		lsp_format = 'fallback',
	},
	log_level = vim.log.levels.INFO,
}
require('oil').setup {}
require('java').setup {}

-- Dark background, low-key palette; treesitter @groups are styled by the theme itself.
vim.cmd.colorscheme('kanagawa')

-- LSP configuration

vim.lsp.config('*', {
	root_markers = { '.git' },
	on_attach = function(client, bufnr)
		vim.lsp.completion.enable(true, client.id, bufnr, {
			autotrigger = true,
			convert = function(item)
				return { abbr = item.label:gsub("%b()", "") }
			end,
		})
		vim.keymap.set("i", "<C-space>", vim.lsp.completion.get, { desc = "trigger autocompletion" })
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "go to definition" })
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "go to declaration" })
	end
})

vim.lsp.config('lua_ls', {
	cmd = { 'lua-language-server', '--stdio' },
	filetypes = { 'lua' }
})

vim.lsp.config('js_ls', {
	cmd = { 'typescript-language-server', '--stdio' },
	filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }
})
vim.lsp.config('kotlin_lsp', {
	single_file_support = true,
})
vim.lsp.config('kotlin_ls', {
	cmd = { 'kotlin-language-server' },
	filetypes = { 'kotlin' },
	root_markers = { 'build.gradle.kts', 'pom.xml', 'build.gradle' }
})
vim.lsp.config('csharp_ls', {
	cmd = { os.getenv('HOME') .. '/language-server/csharp-ls.sh' },
})

vim.lsp.enable({ 'lua_ls', 'js_ls', 'kotlin_lsp', 'kotlin_ls', 'jdtls', 'csharp_ls' })
