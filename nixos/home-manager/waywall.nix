{ config, pkgs, ... }:

{

  home.packages = with pkgs; [
    waywall 
    ninjabrain-bot
  ];

  home.file.".config/waywall".source = ../resources/dots/waywall;

}