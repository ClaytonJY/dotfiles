{
  config,
  lib,
  pkgs,
  ...
}:

let
  rules = [
    ./github-reads.rules
    ./write-prompts.rules
    ./project-checks.rules
  ];
in

{
  programs.codex = {
    enable = true;
    mutableSettings = true;

    settings = {
      # Nixpkgs ships the complete daemon package but disables auto-start by default.
      features.daemon_auto_start = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
      default_permissions = "workspace-with-uv";
      permissions.workspace-with-uv = {
        extends = ":workspace";
        filesystem."${config.home.homeDirectory}/.cache/uv" = "write";
      };
    };
  };

  # Codex skips symlinked .rules files: https://github.com/openai/codex/issues/32658
  # Let Home Manager retire the old links before installing the regular files.
  home.activation.installCodexRules = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatMapStrings (rule: ''
      run install -Dm600 -T ${rule} "$HOME/.codex/rules/${baseNameOf rule}"
    '') rules
  );
}
