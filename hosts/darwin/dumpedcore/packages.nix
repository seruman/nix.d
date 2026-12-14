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
    localPackages.claude-code
    pkgsUnstable.cloudflared
    pkgsUnstable.cf
    pkgsUnstable.yt-dlp
  ];
}
