#!/usr/bin/env bash
# Install the third-party plugins listed in README.md ("Other installed plugins and skills" > "Community").
# Keep this list in sync with that table.
set -u

plugins=(
  # "forrestchang/andrej-karpathy-skills andrej-karpathy-skills@karpathy-skills"
  "JuliusBrussee/caveman caveman@caveman"
  "blader/humanizer humanizer@humanizer"
  "pbakaus/impeccable impeccable@impeccable"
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
