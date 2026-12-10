{ pkgs, chaotic, ... }: {

  environment.systemPackages = [ pkgs.epic-games-launcher ];

  chaotic.cachyos-eac.enable = true;
  chaotic.cachyos-eac.service.enable = true;
}
