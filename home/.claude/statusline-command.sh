#!/usr/bin/env bash
input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
model=$(echo "$input" | jq -r '.model.display_name // ""')
remaining=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')

# Shorten home directory to ~
home="$HOME"
short_cwd="${cwd/#$home/\~}"

# ANSI colors
blue=$'\033[0;34m'
green=$'\033[0;32m'
yellow=$'\033[0;33m'
cyan=$'\033[0;36m'
dim=$'\033[2m'
reset=$'\033[0m'

# Git branch and dirty state (skip optional locks)
git_branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null)
if [ -n "$git_branch" ]; then
  git_dirty=$(git -C "$cwd" status -s --ignore-submodules=dirty 2>/dev/null)
  if [ -n "$git_dirty" ]; then
    git_info="(${yellow}${git_branch}±${reset})"
  else
    git_info="(${green}${git_branch}${reset})"
  fi
  git_segment=" · $git_info"
else
  git_segment=""
fi

# Model segment
model_segment=""
if [ -n "$model" ]; then
  model_segment=" ${dim}${model}${reset}"
fi

# Context remaining segment
ctx_segment=""
if [ -n "$remaining" ]; then
  ctx_segment=" ${cyan}ctx:$(printf '%.0f' "$remaining")%${reset}"
fi

printf "${blue}%s${reset}%s%s%s\n" "$short_cwd" "$git_segment" "$model_segment" "$ctx_segment"
