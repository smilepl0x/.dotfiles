-- Set <space> as the leader key
-- See `:h mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '

-- Rust tools live in ~/.cargo/bin (rustup). Add them to nvim's own PATH so
-- rust-analyzer, rustfmt and lspconfig's `rustc --print sysroot` call work even
-- when nvim was launched from a shell that didn't source the rustup env file.
local cargo_bin = vim.fn.expand('~/.cargo/bin')
if vim.fn.isdirectory(cargo_bin) == 1 and not vim.env.PATH:find(cargo_bin, 1, true) then
	vim.env.PATH = cargo_bin .. ':' .. vim.env.PATH
end

-- The .NET SDK installed by dotnet-install.sh lives in ~/.dotnet, which is not
-- on PATH by default. Mason needs `dotnet` to install the C# language server.
local dotnet_root = vim.fn.expand('~/.dotnet')
if vim.fn.executable('dotnet') == 0 and vim.fn.executable(dotnet_root .. '/dotnet') == 1 then
	vim.env.DOTNET_ROOT = dotnet_root
	vim.env.PATH = dotnet_root .. ':' .. vim.env.PATH
end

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
vim.keymap.set('n', '<Leader><Leader>', ':FzfLua files<CR>', { noremap = true, desc = 'Fuzzy file search' })

-- Fuzzy search / navigation (fzf-lua). All are discoverable via which-key under <Leader>s.
vim.keymap.set('n', '<Leader>sg', ':FzfLua live_grep<CR>', { desc = 'Search text in project' })
vim.keymap.set('v', '<Leader>sg', ':FzfLua grep_visual<CR>', { desc = 'Search selection in project' })
vim.keymap.set('n', '<Leader>sb', ':FzfLua buffers<CR>', { desc = 'Search open buffers' })
vim.keymap.set('n', '<Leader>sr', ':FzfLua oldfiles<CR>', { desc = 'Search recent files' })
vim.keymap.set('n', '<Leader>ss', ':FzfLua lsp_document_symbols<CR>', { desc = 'Search symbols in current file' })
vim.keymap.set('n', '<Leader>sS', ':FzfLua lsp_workspace_symbols<CR>', { desc = 'Search symbols in workspace' })
vim.keymap.set('n', '<Leader>sd', ':FzfLua diagnostics_document<CR>', { desc = 'Search diagnostics in file' })
vim.keymap.set('n', '<Leader>sD', ':FzfLua diagnostics_workspace<CR>', { desc = 'Search diagnostics in workspace' })
vim.keymap.set('n', '<Leader>sc', ':FzfLua commands<CR>', { desc = 'Search commands' })
vim.keymap.set('n', '<Leader>sh', ':FzfLua help_tags<CR>', { desc = 'Search help docs' })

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
	-- Mason: install LSP servers, linters, formatters
	'https://github.com/williamboman/mason.nvim',
	'https://github.com/williamboman/mason-lspconfig.nvim',
	'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
	-- Tree-sitter: install parsers for syntax highlighting
	'https://github.com/nvim-treesitter/nvim-treesitter',
	-- Fuzzy picker
	'https://github.com/ibhagwan/fzf-lua',
	-- Keymap discoverability (press <Leader> and wait)
	'https://github.com/folke/which-key.nvim',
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
require('which-key').setup {}
require('mini.completion').setup {}
require('quicker').setup {}
require('gitsigns').setup {}
require('conform').setup {
	formatters = {
		-- rustup isn't always on nvim's PATH; point rustfmt at its proxy directly.
		rustfmt = { command = vim.fn.expand('~/.cargo/bin/rustfmt') },
	},
	formatters_by_ft = {
		javascript = { 'prettierd' },
		markdown = { 'prettierd' },
		kotlin = { 'ktlint' },
		rust = { 'rustfmt' },
	},
	format_on_save = {
		timeout_ms = 1000,
		lsp_format = 'fallback',
	},
	log_level = vim.log.levels.INFO,
}
require('oil').setup {}
require('java').setup {}

require('mason').setup {}
require('mason-lspconfig').setup {
	ensure_installed = { 'rust_analyzer', 'lua_ls', 'ts_ls', 'kotlin_language_server', 'jdtls', 'csharp_ls' },
}

-- Formatters/linters that conform.nvim expects, installed the same way.
-- rustfmt is intentionally left to rustup (~/.cargo/bin), since it ships with
-- the Rust toolchain rather than as a standalone Mason package.
require('mason-tool-installer').setup {
	ensure_installed = {
		'prettierd',
		'ktlint',
	},
	run_on_start = true,
	auto_update = false,
}

local ok_ts, ts = pcall(require, 'nvim-treesitter')
if ok_ts then
	ts.setup {}
	ts.install {
		'bash', 'c', 'cpp', 'css', 'diff', 'html', 'javascript', 'json',
		'json5', 'kotlin', 'lua', 'markdown', 'markdown_inline', 'python',
		'rust', 'toml', 'tsx', 'typescript', 'vim', 'xml', 'yaml', 'scss',
	}
end

-- Enable tree-sitter highlighting for the languages we use. The new
-- nvim-treesitter API installs parsers but does not enable highlighting.
vim.api.nvim_create_autocmd('FileType', {
	pattern = {
		'bash', 'c', 'cpp', 'css', 'diff', 'html', 'javascript',
		'javascriptreact', 'json', 'json5', 'kotlin', 'lua', 'markdown',
		'python', 'rust', 'toml', 'typescript', 'typescriptreact',
		'vim', 'xml', 'yaml', 'scss',
	},
	callback = function()
		pcall(vim.treesitter.start)
	end,
})

-- Dark background, low-key palette; treesitter @groups are styled by the theme itself.
vim.cmd.colorscheme('kanagawa')

-- LSP configuration

local mason_bin = vim.fn.stdpath('data') .. '/mason/bin'
if vim.fn.isdirectory(mason_bin) == 1 and not vim.env.PATH:find(mason_bin, 1, true) then
	vim.env.PATH = mason_bin .. ':' .. vim.env.PATH
end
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

		-- rust-analyzer sends inlay hints; nvim needs to be told to display them.
		-- On a cold start the server may not be ready for the first refresh, so
		-- retry once it has loaded the Cargo workspace (upstream nvim issue #33391).
		if client.name == 'rust_analyzer' and vim.lsp.inlay_hint then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
			local function retry_hints()
				if vim.api.nvim_buf_is_valid(bufnr)
					and #vim.lsp.inlay_hint.get({ bufnr = bufnr }) == 0
				then
					vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
					vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
				end
			end
			vim.defer_fn(retry_hints, 15000)
			vim.defer_fn(retry_hints, 30000)
		end
	end
})

vim.lsp.config('rust_analyzer', {
	cmd = { mason_bin .. '/rust-analyzer' },
	filetypes = { 'rust' },
	root_markers = { 'Cargo.toml', '.git' },
	single_file_support = true, -- so standalone .rs files work while learning
	settings = {
		['rust-analyzer'] = {
			-- Show Clippy warnings/lints instead of plain rustc warnings on :w.
			check = { command = 'clippy' },
			-- Keep inlay hints to the two most useful kinds; the rest are noise.
			inlayHints = {
				enable = true,
				typeHints = { enable = true },
				parameterHints = { enable = true },
				chainingHints = { enable = false },
				closingBraceHints = { enable = false },
				impliedDynTraitHints = { enable = false },
				genericParameterHints = {
					const = { enable = false },
					lifetime = { enable = false },
					type = { enable = false },
				},
				lifetimeElisionHints = { enable = 'never' },
				implicitDrops = { enable = false },
			},
		},
	},
})

vim.lsp.config('lua_ls', {
	cmd = { mason_bin .. '/lua-language-server', '--stdio' },
	filetypes = { 'lua' }
})

vim.lsp.config('ts_ls', {
	cmd = { mason_bin .. '/typescript-language-server', '--stdio' },
	filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }
})
vim.lsp.config('csharp_ls', {
	cmd = { mason_bin .. '/csharp-ls' },
})

vim.lsp.enable({ 'lua_ls', 'ts_ls', 'rust_analyzer', 'kotlin_language_server', 'jdtls', 'csharp_ls' })
