{ pkgs }:
with pkgs;
[
    tmux
    nushell
    tuicr

    # Git
    git
    gh
    gh-stack

    # Editor
    neovim
    tree-sitter

    # CLI Utils
    bat
    delta
    fd
    fzf
    ripgrep
    starship

    # Python
    uv
    ruff
    # ty ? 

    # Rust
    rustup
]
