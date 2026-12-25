{
  lib,
  pkgs,
  vars ? { },
  ...
}:
let
  get = path: default: lib.attrByPath path default vars;
  blenderEnabled = get [ "features" "blender" "enable" ] false;
  packageNames = get [ "users" "extraPackages" ] [ ];
in
{
  assertions = [
    {
      assertion = !(blenderEnabled && builtins.elem "blender" packageNames);
      message = "Blender is declared twice; use features.blender.enable instead of users.extraPackages.";
    }
  ];

  home.packages = lib.optional blenderEnabled pkgs.blender;
}
