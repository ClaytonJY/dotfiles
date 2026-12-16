{ pkgs, config, ... }:

pkgs.runCommand "codex-rules"
  {
    nativeBuildInputs = [
      pkgs.codex
      pkgs.jq
    ];
  }
  ''
    export HOME="$TMPDIR/home"
    export CODEX_HOME="$HOME/.codex"
    rules="$CODEX_HOME/rules"
    mkdir -p "$rules"
    echo '# saved approvals' > "$rules/default.rules"
    echo '# private rules' > "$rules/private.rules"

    # Exercise the real activation step with Home Manager's live-run behavior.
    run() { "$@"; }
    ${config.home.activation.installCodexRules.data}

    grep -Fxq '# saved approvals' "$rules/default.rules"
    grep -Fxq '# private rules' "$rules/private.rules"
    for name in github-reads project-checks write-prompts; do
      test -f "$rules/$name.rules" && test ! -L "$rules/$name.rules" || exit 1
    done

    # Passing -r to execpolicy bypasses startup discovery.
    codex debug prompt-input | jq -r '.. | strings' > prompt
    grep -Fq '["gh", "issue", "[list|view]"]' prompt
    grep -Fq '["just", "[check|fmt-check|mypy|test|test-cov|alembic-check]"]' prompt

    # Prompt-only rules do not appear in the list of approved prefixes.
    codex execpolicy check -r "$rules/write-prompts.rules" -- git push |
      jq -e '.decision == "prompt"' > /dev/null
    touch "$out"
  ''
