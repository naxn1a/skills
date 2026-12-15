#!/usr/bin/env bash
# Install the third-party plugins listed in README.md ("Other installed plugins and skills" > "Community").
# Keep this list in sync with that table.
#
# Usage: install-plugins.sh <profile>
#   <profile> picks the Claude config dir (CLAUDE_CONFIG_DIR):
#     default -> ~/.claude
#     <name>  -> ~/.claude-<name>   (e.g. dev -> ~/.claude-dev)
set -u

if (($# < 1)) || [[ -z "$1" ]]; then
  echo "Error: missing Claude profile." >&2
  echo "Usage: $0 <profile>   (e.g. default, dev, work)" >&2
  exit 1
fi

profile="$1"
if [[ "$profile" == "default" ]]; then
  config_dir="$HOME/.claude"
else
  config_dir="$HOME/.claude-$profile"
fi
[[ -d "$config_dir" ]] || { echo "Error: profile dir not found: $config_dir" >&2; exit 1; }
export CLAUDE_CONFIG_DIR="$config_dir"
echo "Using profile '$profile' ($CLAUDE_CONFIG_DIR)"

plugins=(
  "JuliusBrussee/caveman caveman@caveman"
  "DietrichGebert/ponytail ponytail@ponytail"
)

command -v claude >/dev/null || { echo "claude CLI not found" >&2; exit 1; }

failed=()
for entry in "${plugins[@]}"; do
  read -r repo plugin <<<"$entry"
  echo "==> $plugin ($repo)"
  # Adding an already-known marketplace fails harmlessly; install step decides success.
  claude plugin marketplace add "$repo" || true
  claude plugin install "$plugin" || failed+=("$plugin")
done

if ((${#failed[@]})); then
  echo "Failed: ${failed[*]}" >&2
  exit 1
fi
echo "All plugins installed."
