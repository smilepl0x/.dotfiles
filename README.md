# dotfiles

Neovim, Bash, Git, and Kitty configuration. Everything here is meant to be
cloned onto a new machine; personal and machine-specific settings stay in
untracked `*.local` files.

## Requirements

- **Neovim 0.12 or newer** — the config uses `vim.pack`, `vim.lsp.config`, and
  `vim.lsp.enable`.
- `git`, `curl`, `tar`, and `unzip` — for plugins, Mason packages, and parsers.
- A C compiler (`gcc` or `clang`) and `make` — nvim-treesitter compiles parsers.
- `ripgrep`, `fd`, and `fzf` — used by fzf-lua.
- **Node.js + npm** — required by `ts_ls` and `prettierd`.
- **rustup** — provides `rustc`, `cargo`, `rustfmt`, and `clippy` for Rust.
- **JDK 21+** — required by `jdtls` and `kotlin_language_server`.
- **.NET SDK** — required by the C# language server. Install it with the
  official `dotnet-install.sh` into `~/.dotnet`, or make `dotnet` available on
  `PATH`. The Neovim config automatically adds `~/.dotnet` to `PATH` when it
  finds `~/.dotnet/dotnet`.
- Optional: a Nerd Font symbols font for plugins/statuslines. The configured
  Kitty font is included in `kitty/fonts/`.

## Setup

### 1. Clone the repository

```bash
git clone git@github.com:smilepl0x/.dotfiles.git ~/.dotfiles
```

### 2. Symlink the tracked files

Back up any existing files first, then:

```bash
mkdir -p ~/.config

ln -sfn ~/.dotfiles/.bashrc    ~/.bashrc
ln -sfn ~/.dotfiles/.gitconfig ~/.gitconfig
ln -sfn ~/.dotfiles/nvim       ~/.config/nvim
ln -sfn ~/.dotfiles/kitty      ~/.config/kitty
```

### 3. Create your local, untracked files

Git identity (`~/.gitconfig.local`):

```ini
[user]
	name  = Your Name
	email = you@example.com
```

Optional machine-specific shell settings (`~/.bashrc.local`), for example:

```bash
alias projects='cd ~/Projects'
export PATH="$HOME/.local/bin:$PATH"
```

These files are intentionally not tracked. Never commit names, e-mail
addresses, secrets, or machine-specific paths.

### 4. Install the Kitty font (optional)

```bash
mkdir -p ~/.local/share/fonts
cp ~/.dotfiles/kitty/fonts/*.ttf ~/.local/share/fonts/
fc-cache -f
```

### 5. Add the Rust components

```bash
rustup component add rustfmt clippy
```

### 6. Start Neovim

```bash
nvim
```

On first launch Neovim will:

1. Install all plugins with `vim.pack`.
2. Install LSP servers and formatters with Mason.
3. Download and compile the configured tree-sitter parsers.

This requires network access and may take several minutes. Restart Neovim once
after the parsers finish compiling. Check progress with:

```vim
:Mason
:MasonLog
:checkhealth
```

## What gets installed automatically

Mason manages these on first launch:

| Tool | Purpose |
|---|---|
| `rust_analyzer` | Rust LSP |
| `lua_ls` | Lua LSP |
| `ts_ls` | JavaScript/TypeScript LSP |
| `kotlin_language_server` | Kotlin LSP |
| `jdtls` | Java LSP (via nvim-java) |
| `csharp_ls` | C# LSP (Mason package `csharp-language-server`) |
| `prettierd` | JavaScript/Markdown formatter |
| `ktlint` | Kotlin formatter |

`rustfmt` is provided by rustup rather than Mason, and `conform.nvim` points at
`~/.cargo/bin/rustfmt` directly.

Tree-sitter parsers are installed for Bash, C, C++, CSS, Diff, HTML,
JavaScript, JSON, JSON5, Kotlin, Lua, Markdown, Python, Rust, TOML,
TypeScript, Vim, XML, YAML, and SCSS.

## Language support

| Language | LSP | Formatter | Tree-sitter |
|---|---|---|---|
| Rust | `rust_analyzer` | `rustfmt` | yes |
| Lua | `lua_ls` | — | yes |
| JavaScript/TypeScript | `ts_ls` | `prettierd` | yes |
| Kotlin | `kotlin_language_server` | `ktlint` | yes |
| Java | `jdtls` | — | no |
| C# | `csharp_ls` | — | no |
| Markdown | — | `prettierd` | yes |
| Python, C/C++, HTML, CSS, JSON, YAML, TOML, XML, Bash, Vim, Diff, SCSS | — | — | yes |

Python and C/C++ currently have syntax highlighting only. To add LSPs, add
`pyright` or `clangd` to Mason's `ensure_installed` list and to
`vim.lsp.enable()` in `nvim/init.lua`. Add `java` or `c_sharp` to the
nvim-treesitter install list if you want highlighting for those languages.

## Troubleshooting

- **A language server does not start:** run `:MasonLog` and confirm the server
  is installed with `:Mason`.
- **Mason cannot find `dotnet`:** install the .NET SDK into `~/.dotnet` or put
  `dotnet` on `PATH`. Then run `:MasonInstall csharp-language-server`.
- **Tree-sitter errors after an update:** run `:checkhealth nvim-treesitter` and
  restart Neovim.
- **Plugins are missing:** run `:lua vim.pack.update()` or restart Neovim with
  network access.

## Updating these files

Do **not** include personal information such as names, e-mail addresses,
secrets, or passwords. Keep machine-specific settings in `~/.bashrc.local` and
`~/.gitconfig.local`, and keep this repository general.
