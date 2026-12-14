{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
  ];

  home.file.".local/bin/codex".source = config.lib.file.mkOutOfStoreSymlink (
    if pkgs.stdenv.hostPlatform.isDarwin then
      "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex"
    else
      "/usr/lib/chatgpt/resources/codex"
  );

  xdg.configFile."fish/completions/codex.fish".text = "codex completion fish | source";

  programs.ghostty = {
    enable = true;
    settings = {
      # Use the managed Fish regardless of the account's login shell.
      command = "${config.home.profileDirectory}/bin/fish --login";
      font-family = "FiraCode Nerd Font";
    };
  };
}
