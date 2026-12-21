{ config, pkgs, ... }:

{
  home.sessionPath = [ "$HOME/.docker/bin" ];

  programs.codex.package = null;
  home.file.".local/bin/codex".source =
    config.lib.file.mkOutOfStoreSymlink "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex";
  xdg.configFile."fish/completions/codex.fish".text = "codex completion fish | source";

  programs.ghostty = {
    # The native, signed macOS app; pkgs.ghostty is the Linux source build.
    package = pkgs.ghostty-bin;
    # Updates belong to flake.lock and Home Manager.
    settings.auto-update = "off";
  };
}
