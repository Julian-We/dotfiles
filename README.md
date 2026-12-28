# dotfiles

Shared config for my Macs. The files here are symlinked into place, so `git status` in this repo shows
anything that changed on a machine.

## What's included

| Config | Features |
|---|---|
| Neovim (LazyVim) | Python with uv (`<leader>v`, `<leader>rr`), debugging, tests, Quarto, LaTeX (LuaLaTeX), CSV table view, minimap |
| zsh | Starship prompt, autosuggestions, syntax highlighting, `sshopen <host> <path>` |
| Starship | Prompt with hostname |
| WezTerm, btop, fish, marimo, opencode | Appearance and basic settings |

Optional tools: `brew install uv starship zsh-autosuggestions zsh-syntax-highlighting`. The config also
works without them; without uv, Python files run with the project's `.venv` or the default `python`.

## What stays on each machine

- `~/.zshrc.local`: conda, mamba, node and other machine-specific paths. Not tracked.
- `~/.config/gh`: GitHub CLI account settings. Not tracked.

`conda init` and similar tools write to `~/.zshrc`. Move what they add to `~/.zshrc.local`.

## Setting up a machine

1. Back up the current files, including `~/.config/gh`. If `~/.config` or the home folder is itself a git
   checkout of this repo, pulling removes the `gh` files, which are no longer tracked.
2. Clone the repo:
   ```sh
   git clone https://github.com/Julian-We/dotfiles.git ~/dotfiles
   ```
3. Create `~/.zshrc.local` before linking `.zshrc`, otherwise conda won't load. The example has the
   MacNugget paths (`/opt/anaconda3`):
   ```sh
   cp ~/dotfiles/.zshrc.local.example ~/.zshrc.local
   ```
4. Move the old files out of the way, then link the new ones:
   ```sh
   mkdir -p ~/.config/btop ~/.config/fish
   for f in .zshrc .wezterm.lua .config/starship.toml .config/nvim .config/btop/btop.conf .config/fish/config.fish; do
     mkdir -p ~/dotfiles-old/"$(dirname "$f")"
     [ -e ~/"$f" ] && mv ~/"$f" ~/dotfiles-old/"$f"
     ln -s ~/dotfiles/"$f" ~/"$f"
   done
   ```
   opencode and marimo can be linked the same way where they are used.
5. Open a new terminal, start Neovim and run `:Lazy restore` to get the pinned plugin versions.
