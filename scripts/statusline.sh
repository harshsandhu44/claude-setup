#!/usr/bin/env bash
# statusline — left: session name + dir + git branch/status context% and 5h rate limit%

input=$(cat)

cwd=$(echo "$input" | jq -r '.cwd // empty')
[ -z "$cwd" ] && cwd=$(pwd)

dir_name=$(basename "$cwd")

# ANSI colors
cyan=$'\033[36m'
blue=$'\033[34m'
red_bold=$'\033[1;31m'
yellow=$'\033[33m'
green=$'\033[32m'
reset=$'\033[0m'

session_name=$(echo "$input" | jq -r '.session_name // empty')

# Left side: session + directory + git
left_plain="${dir_name}"
left_colored="${cyan}${dir_name}${reset}"

if [ -n "$session_name" ]; then
  if [ ${#session_name} -gt 10 ]; then
    session_name="${session_name:0:10}..."
  fi
  left_plain="${session_name} • ${left_plain}"
  left_colored="${reset}${session_name} • ${left_colored}"
fi

branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
if [ -n "$branch" ]; then
  if git -C "$cwd" --no-optional-locks diff --quiet 2>/dev/null && git -C "$cwd" --no-optional-locks diff --cached --quiet 2>/dev/null; then
    left_plain="${left_plain} git:(${branch})"
    left_colored="${left_colored} ${blue}git:(${red_bold}${branch}${blue})${reset}"
  else
    left_plain="${left_plain} git:(${branch}) x"
    left_colored="${left_colored} ${blue}git:(${red_bold}${branch}${blue}) ${yellow}x${reset}"
  fi
fi

used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')

if [ -n "$used_pct" ]; then
  used_int=$(printf '%.0f' "$used_pct")
  left_plain="${left_plain}  ctx:${used_int}%"
  left_colored="${left_colored}  ${green}ctx:${used_int}%${reset}"
fi

if [ -n "$five_pct" ]; then
  five_int=$(printf '%.0f' "$five_pct")
  left_plain="${left_plain}  5h:${five_int}%"
  left_colored="${left_colored}  ${yellow}5h:${five_int}%${reset}"
fi

printf '%s\n' "${left_colored}"
