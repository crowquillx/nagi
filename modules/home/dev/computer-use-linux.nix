{
  lib,
  pkgs,
  vars ? { },
  config,
  ...
}:
let
  get = path: default: lib.attrByPath path default vars;
  enabled = get [ "features" "mcp" "computerUseLinux" "enable" ] false;
  packageNames = get [ "users" "extraPackages" ] [ ];
  pkg = lib.attrByPath [ "computer-use-linux" ] null pkgs;
  waylandTarget = config.wayland.systemd.target;
in
{
  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !(enabled && pkg == null);
          message = "features.mcp.computerUseLinux.enable is true, but package 'computer-use-linux' could not be resolved.";
        }
        {
          assertion = !(enabled && builtins.elem "computer-use-linux" packageNames);
          message = "computer-use-linux is declared twice; use features.mcp.computerUseLinux.enable instead of users.extraPackages.";
        }
        {
          assertion = !(enabled && builtins.elem "ydotool" packageNames);
          message = "ydotool is declared twice; use features.mcp.computerUseLinux.enable instead of users.extraPackages.";
        }
      ];
    }
    (lib.mkIf (enabled && pkg != null) {
      home.packages = [
        pkg
        pkgs.ydotool
      ];

      home.sessionVariables = {
        GTK_A11Y = "atspi";
        QT_LINUX_ACCESSIBILITY_ALWAYS_ON = "1";
      };
      systemd.user.sessionVariables = {
        GTK_A11Y = "atspi";
        QT_LINUX_ACCESSIBILITY_ALWAYS_ON = "1";
      };

      dconf = {
        enable = true;
        settings."org/gnome/desktop/interface".toolkit-accessibility = true;
      };

      programs.mcp.enable = true;
      programs.mcp.servers.computer-use-linux = {
        command = lib.getExe pkg;
        args = [ "mcp" ];
      };

      systemd.user.services.ydotoold = {
        Unit = {
          Description = "ydotool user daemon";
          Documentation = "man:ydotool(1) man:ydotoold(8)";
          After = [ waylandTarget ];
          PartOf = [ waylandTarget ];
        };
        Service = {
          ExecStart = "${lib.getExe' pkgs.ydotool "ydotoold"} --socket-path=%t/.ydotool_socket --socket-perm=0600";
          Restart = "on-failure";
          RestartSec = 1;
        };
        Install.WantedBy = [ waylandTarget ];
      };
    })
  ];
}
