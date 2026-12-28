# Shared zsh config, tracked in the dotfiles repo.
# Machine-specific setup (conda, mamba, node, ...) belongs in ~/.zshrc.local, which is not tracked.
# See .zshrc.local.example.
[ -r "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

export PATH="$HOME/.local/bin:$PATH"
[ -d /Applications/WezTerm.app ] && export PATH="$PATH:/Applications/WezTerm.app/Contents/MacOS"

# Prompt
command -v starship >/dev/null && eval "$(starship init zsh)"

# Make the Delete key delete forward
bindkey '^[[3~' delete-char

# Copy a file from a remote host and open it: sshopen <host> <path>
sshopen() {
    scp "$1:$2" "/tmp/$(basename "$2")" && open "/tmp/$(basename "$2")"
}

# Plugins, loaded only if installed: brew install zsh-autosuggestions zsh-syntax-highlighting
if command -v brew >/dev/null; then
    _share="$(brew --prefix)/share"
    # Syntax highlighting has to be loaded last
    for _plugin in zsh-autosuggestions zsh-syntax-highlighting; do
        [ -r "$_share/$_plugin/$_plugin.zsh" ] && source "$_share/$_plugin/$_plugin.zsh"
    done
    unset _share _plugin
fi
