{
  lib,
  pkgs,
  vars ? { },
  ...
}:
let
  get = path: default: lib.attrByPath path default vars;
  kdenliveEnabled = get [ "features" "videoEditing" "kdenlive" "enable" ] false;
  davinciResolveEnabled = get [ "features" "videoEditing" "davinciResolve" "enable" ] false;
  davinciResolveEdition = get [ "features" "videoEditing" "davinciResolve" "edition" ] "free";
  packageNames = get [ "users" "extraPackages" ] [ ];

  davinciResolvePackageName =
    if davinciResolveEdition == "studio" then "davinci-resolve-studio" else "davinci-resolve";
in
{
  assertions = [
    {
      assertion = !(kdenliveEnabled && builtins.elem "kdePackages.kdenlive" packageNames);
      message = "Kdenlive is declared twice; use features.videoEditing.kdenlive.enable instead of users.extraPackages.";
    }
    {
      assertion =
        !(
          davinciResolveEnabled
          && builtins.any (
            name:
            builtins.elem name [
              "davinci-resolve"
              "davinci-resolve-studio"
            ]
          ) packageNames
        );
      message = "DaVinci Resolve is declared twice; use features.videoEditing.davinciResolve instead of users.extraPackages.";
    }
  ];

  home.packages =
    lib.optional kdenliveEnabled pkgs.kdePackages.kdenlive
    ++ lib.optional davinciResolveEnabled pkgs.${davinciResolvePackageName};
}
