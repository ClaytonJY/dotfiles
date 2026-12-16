{ config, ... }:

{
  programs.codex = {
    enable = true;
    # GUI profiles use the desktop app's CLI. The VM installs its own package.
    package = null;
    mutableSettings = true;

    rules = {
      github-reads = ./github-reads.rules;
      write-prompts = ./write-prompts.rules;
      project-checks = ./project-checks.rules;
    };

    settings = {
      default_permissions = "workspace-with-uv";
      permissions.workspace-with-uv = {
        extends = ":workspace";
        filesystem."${config.home.homeDirectory}/.cache/uv" = "write";
      };
    };
  };
}
