#!/usr/bin/env bash
# Usage: bash scripts/check.sh [check...]
# Runs every check a pull request must pass, or only the named ones:
# bats, shellcheck, markdown, skills, plugin, version, links, voice.
# Needs Node.js, uv and jq. Downloads the pinned tools on first use.
# shellcheck disable=SC2329 # The loop at the end calls each check by name.
set -euo pipefail

bats_version=1.13.0
shellcheck_version=0.11.0.1
skills_version=1.10.1
claude_code_version=2.1.358

cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

files_named() {
  find . -type f -name "$1" -not -path './.git/*' -not -path '*/.vale/*'
}

check_bats() {
  files_named '*.bats' | xargs npx --yes "bats@$bats_version"
}

check_shellcheck() {
  { files_named '*.sh'; files_named '*.bats'; } |
    xargs uvx --from "shellcheck-py==$shellcheck_version" shellcheck
}

check_markdown() {
  bash skills/docs/scripts/lint-docs.sh --no-vale .
}

# The installer only warns about a skill it skips, so install them all and
# look for each folder in the result.
check_skills() {
  local project="$tmp/project" folder result=0
  mkdir "$project"
  (cd "$project" && DISABLE_TELEMETRY=1 npx --yes "skills@$skills_version" add "$root" \
    --skill '*' --agent universal --copy --yes) >"$tmp/install.log" 2>&1 </dev/null ||
    { cat "$tmp/install.log"; return 1; }

  for folder in skills/*/; do
    folder=${folder%/}
    cmp -s "$folder/SKILL.md" "$project/.agents/$folder/SKILL.md" && continue
    echo "$folder: not installed under its folder name. Check the name and description in its SKILL.md."
    result=1
  done
  return "$result"
}

claude_plugin() {
  CLAUDE_CONFIG_DIR="$tmp/claude" npx --yes "@anthropic-ai/claude-code@$claude_code_version" plugin "$@" </dev/null
}

# Two manifests name the version, and the skills are listed by hand, so both
# can fall behind.
manifests_agree() {
  local plugin_version listed_version result=0
  plugin_version=$(jq -r .version .claude-plugin/plugin.json)
  listed_version=$(jq -r '.plugins[0].version' .claude-plugin/marketplace.json)
  if [ "$plugin_version" != "$listed_version" ]; then
    echo "plugin.json has version $plugin_version, but marketplace.json has $listed_version."
    result=1
  fi

  if ! diff <(printf './%s\n' skills/*/ | sed 's|/$||' | sort) \
    <(jq -r '.skills[]' .claude-plugin/plugin.json | sort); then
    echo 'The skills in plugin.json (>) are not the folders in skills/ (<).'
    result=1
  fi
  return "$result"
}

# Claude's apps refuse or leave out symlinks, which would break a skill there.
check_plugin() {
  local links
  links=$(find skills -type l)
  if [ -n "$links" ]; then
    echo "The plugin can't contain symlinks:"
    echo "$links"
    return 1
  fi

  manifests_agree &&
    claude_plugin validate . &&
    claude_plugin marketplace add "$root" &&
    claude_plugin install janeriklysander-skills@janeriklysander
}

# Claude only updates an installed plugin when its version changes.
check_version() {
  local base published
  base=$(git merge-base origin/main HEAD) || return 1
  git diff --quiet "$base" -- skills .claude-plugin && return
  published=$(git show "$base:.claude-plugin/plugin.json" | jq -r .version)
  [ "$(jq -r .version .claude-plugin/plugin.json)" != "$published" ] && return
  echo "The plugin changed but its version is still $published. Raise it in both files in .claude-plugin/."
  return 1
}

# Prints "line<TAB>target" for each link outside code.
links_in() {
  awk '
    match($0, /^ *(````*|~~~~*)/) {
      marker = substr($0, RSTART, RLENGTH)
      gsub(/ /, "", marker)
      if (fence == "") { fence = marker; next }
      if (index(marker, fence) == 1) { fence = ""; next }
    }
    fence != "" { next }
    {
      gsub(/`[^`]*`/, "")
      while (match($0, /\]\([^) ]+/)) {
        print FNR "\t" substr($0, RSTART + 2, RLENGTH - 2)
        $0 = substr($0, RSTART + RLENGTH)
      }
    }
  ' "$1"
}

check_links() {
  local file line target result=0
  while IFS= read -r file; do
    while IFS=$'\t' read -r line target; do
      case $target in
        '...' | '#'* | *://* | mailto:*) continue ;;
      esac
      [ -e "$(dirname "$file")/${target%%#*}" ] && continue
      echo "$file:$line: $target does not exist"
      result=1
    done < <(links_in "$file")
  done < <(files_named '*.md')
  return "$result"
}

check_voice() {
  cmp skills/message/VOICE.md skills/user-tone-of-voice/VOICE.md
}

[ "$#" -gt 0 ] || set -- bats shellcheck markdown skills plugin version links voice

failed=0
for name in "$@"; do
  declare -F "check_$name" >/dev/null || { echo "Unknown check: $name" >&2; exit 2; }
  echo "==> $name"
  if "check_$name"; then
    echo "$name: passed"
  else
    echo "$name: failed"
    failed=1
  fi
done
exit "$failed"
