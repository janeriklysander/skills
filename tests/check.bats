#!/usr/bin/env bats

bats_require_minimum_version 1.5.0

setup() {
  repo="$BATS_TEST_TMPDIR/repo"
  mkdir "$repo"
  cp -R "$BATS_TEST_DIRNAME"/../{.claude-plugin,AGENTS.md,CONTEXT.md,README.md,LICENSE,scripts,skills} "$repo"
}

check() {
  run bash "$repo/scripts/check.sh" "$@"
}

set_version() {
  local manifest="$repo/.claude-plugin/$1.json"
  sed -i.bak "s/\"version\": .*/\"version\": \"$2\",/" "$manifest"
}

# Makes the current files the ones that are on GitHub's main branch.
publish() {
  git -C "$repo" init --quiet
  git -C "$repo" add --all
  git -C "$repo" -c user.name=Test -c user.email=test@example.com commit --quiet --message Publish
  git -C "$repo" update-ref refs/remotes/origin/main HEAD
}

@test "a failing check doesn't hide the ones after it" {
  echo '[guide](missing.md)' >>"$repo/README.md"
  echo 'Always shout.' >>"$repo/skills/user-tone-of-voice/VOICE.md"
  echo 'Always whisper.' >"$repo/skills/message/VOICE.md"

  check links voice

  [ "$status" -ne 0 ]
  [[ $output == *'links: failed'* ]]
  [[ $output == *'voice: failed'* ]]
}

@test "an unknown check is refused" {
  check spelling

  [ "$status" -ne 0 ]
}

@test "a broken script fails its Bats tests" {
  echo 'exit 1' >"$repo/skills/address-pr-comments/scripts/reply-to-thread.sh"

  check bats

  [ "$status" -ne 0 ]
}

@test "an unquoted variable fails ShellCheck" {
  # shellcheck disable=SC2016 # The mistake is the literal text $1.
  echo 'rm $1' >>"$repo/skills/docs/scripts/lint-docs.sh"

  check shellcheck

  [ "$status" -ne 0 ]
}

@test "a skipped heading level fails markdownlint" {
  printf '\n#### Too deep\n' >>"$repo/CONTEXT.md"

  check markdown

  [ "$status" -ne 0 ]
}

@test "an installed Vale can't fail the markdown check" {
  mkdir "$BATS_TEST_TMPDIR/bin"
  printf '#!/usr/bin/env bash\nexit 1\n' >"$BATS_TEST_TMPDIR/bin/vale"
  chmod +x "$BATS_TEST_TMPDIR/bin/vale"
  PATH="$BATS_TEST_TMPDIR/bin:$PATH"

  check markdown

  [ "$status" -eq 0 ]
}

@test "a skill without a description fails the skill check" {
  sed -i.bak '/^description:/d' "$repo/skills/message/SKILL.md"

  check skills

  [ "$status" -ne 0 ]
  [[ $output == *'skills/message'* ]]
}

@test "a skill named differently from its folder fails the skill check" {
  sed -i.bak 's/^name: message$/name: letter/' "$repo/skills/message/SKILL.md"

  check skills

  [ "$status" -ne 0 ]
  [[ $output == *'skills/message'* ]]
}

@test "two skills with each other's names fail the skill check" {
  sed -i.bak 's/^name: message$/name: docs/' "$repo/skills/message/SKILL.md"
  sed -i.bak 's/^name: docs$/name: message/' "$repo/skills/docs/SKILL.md"

  check skills

  [ "$status" -ne 0 ]
}

@test "a folder without a SKILL.md fails the skill check" {
  mkdir "$repo/skills/unfinished"

  check skills

  [ "$status" -ne 0 ]
  [[ $output == *'skills/unfinished'* ]]
}

@test "the plugin installs from its marketplace" {
  check plugin

  [ "$status" -eq 0 ]
}

@test "a marketplace that points outside the plugin fails the plugin check" {
  sed -i.bak 's|"source": "./"|"source": "./missing"|' "$repo/.claude-plugin/marketplace.json"

  check plugin

  [ "$status" -ne 0 ]
}

@test "a skill missing from the plugin's list fails the plugin check" {
  sed -i.bak '/skills\/message"/d' "$repo/.claude-plugin/plugin.json"

  check plugin

  [ "$status" -ne 0 ]
  [[ $output == *'./skills/message'* ]]
}

@test "different versions in the two manifests fail the plugin check" {
  set_version marketplace 99.0.0

  check plugin

  [ "$status" -ne 0 ]
  [[ $output == *'99.0.0'* ]]
}

@test "a changed skill without a new version fails the version check" {
  publish
  echo 'More advice.' >>"$repo/skills/message/SKILL.md"

  check version

  [ "$status" -ne 0 ]
}

@test "a changed skill with a new version passes the version check" {
  publish
  echo 'More advice.' >>"$repo/skills/message/SKILL.md"
  set_version plugin 99.0.0

  check version

  [ "$status" -eq 0 ]
}

@test "a change outside the plugin passes the version check" {
  publish
  echo 'More to read.' >>"$repo/README.md"

  check version

  [ "$status" -eq 0 ]
}

@test "a symlink in a skill fails the plugin check" {
  ln -s ../docs/SKILL.md "$repo/skills/message/LINK.md"

  check plugin

  [ "$status" -ne 0 ]
  [[ $output == *'skills/message/LINK.md'* ]]
}

@test "a link to a missing file fails the link check" {
  echo '[guide](guides/missing.md)' >>"$repo/skills/docs/SKILL.md"

  check links

  [ "$status" -ne 0 ]
  [[ $output == *'skills/docs/SKILL.md'*'guides/missing.md'* ]]
}

@test "links that are examples pass the link check" {
  cat >>"$repo/README.md" <<'MD'
Link as `[text](url)` or [placeholder](...).

````markdown
```bash
make
```
[widgets](reference/widgets.md)
````
MD

  check links

  [ "$status" -eq 0 ]
}

@test "voice guides that differ fail the voice check" {
  echo 'Always shout.' >"$repo/skills/message/VOICE.md"

  check voice

  [ "$status" -ne 0 ]
}
