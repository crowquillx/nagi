{ lib, vars }:
let
  get = path: default: lib.attrByPath path default vars;
  desktopEnabled = get [ "desktop" "enable" ] true;
  compositor = get [ "desktop" "compositor" ] "umbriel";
  hasUmbriel = compositor == "umbriel";
  hasWaylandCompositor = hasUmbriel;
  sessionShell = get [ "desktop" "sessionShell" ] "noctalia";
  noctaliaCommand = get [ "desktop" "noctalia" "command" ] "nagi-noctalia-shell";
  noctaliaEnable = get [ "desktop" "noctalia" "enable" ] (sessionShell == "noctalia");
  sessionCommands = import ../../../../lib/session-shell-commands.nix {
    inherit noctaliaCommand;
  };
  inherit (sessionCommands) lockCommand;
in
{
  inherit
    hasWaylandCompositor
    sessionShell
    noctaliaEnable
    lockCommand
    ;
  shellOwnsIdle = desktopEnabled && sessionShell == "noctalia" && hasUmbriel;
}
