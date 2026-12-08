{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    unstable.epic-games-launcher

  ];
}
