#!/usr/bin/env zsh 

alias ll="ls -al --color=auto"
alias activate='source $(git rev-parse --show-toplevel)/.venv/bin/activate'
alias act=activate
alias cdg='cd $(git rev-parse --show-toplevel)'

alias pr-open="gh pr view -w || gh pr create -w"

alias select-project="ls ~/projects | fzf "
alias to-project='cd ~/projects/$(select-project)'

alias review-branch='tuicr -r $(git get-reference-commit)..@'

review-pr() {
    gh pr checkout $1
    tuicr pr $1
}


mkpydir() {
    mkdir -p "$1"
    current=""
    for part in ${(s:/:)1}; do
        current="${current:+$current/}$part"
        touch "$current"/__init__.py
    done
}

update-nix-packages() {
    cd ~/.config/nix &&
        nix flake update &&
        nix profile upgrade nix
}
