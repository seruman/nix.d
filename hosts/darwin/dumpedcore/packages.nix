{
  localPackages,
  pkgsUnstable,
  username,
  ...
}:

{
  environment.systemPackages = [
    localPackages.gridcraft
    localPackages.markdown-preview
    localPackages.unfolder
  ];

  home-manager.users.${username}.home.packages = [
    pkgsUnstable.cloudflared
    localPackages.cloudflare-cf
    pkgsUnstable.yt-dlp
  ];
}
