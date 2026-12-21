
{ pkgs, ... }:

{
  programs.havoc = {
    enable = true;

    settings = {
      window = {
        opacity = 230;
        padding = 8;
        margin = false;
        decorations = "auto";
      };

      terminal = {
        scrollback = 10000;
      };

      font = {
        size = 22;
        path = "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFontMono-Regular.ttf";
      };

      bind = {
        "C-S-c" = "copy";
        "C-S-v" = "paste";
        "C-S-r" = "reset";
        "C-S-Delete" = "hard reset";
        "C-S-j" = "scroll down";
        "C-S-k" = "scroll up";
        "C-S-Page_Down" = "scroll down page";
        "C-S-Page_Up" = "scroll up page";
        "C-S-End" = "scroll to bottom";
        "C-S-Home" = "scroll to top";
        "C-S-i" = "zoom in";
        "C-S-o" = "zoom out";
      };

      colors = {
        foreground = "#cdd6f4";
        background = "#1e1e2e";

        # Black
        color0 = "#45475a";
        color8 = "#585b70";

        # Red
        color1 = "#f38ba8";
        color9 = "#f38ba8";

        # Green
        color2 = "#a6e3a1";
        color10 = "#a6e3a1";

        # Yellow
        color3 = "#f9e2af";
        color11 = "#f9e2af";

        # Matcha green accent (replaces standard blue)
        color4 = "#a6e3a1";
        color12 = "#b5e8b1";

        # Pink
        color5 = "#f5c2e7";
        color13 = "#f5c2e7";

        # Cyan / Teal
        color6 = "#94e2d5";
        color14 = "#94e2d5";

        # White
        color7 = "#bac2de";
        color15 = "#a6adc8";
      };
    };
  };
}
