{ pkgs }:
pkgs.writeShellApplication {
  name = "nagi-restart-shell";
  runtimeInputs = [ pkgs.coreutils ];
  text = ''
    if ${pkgs.systemd}/bin/systemctl --user list-unit-files noctalia.service --no-legend 2>/dev/null | read -r _; then
      ${pkgs.systemd}/bin/systemctl --user restart noctalia.service
      exit $?
    fi

    ${pkgs.procps}/bin/pkill -u "$USER" -x noctalia 2>/dev/null || true
    nohup nagi-noctalia-shell >/dev/null 2>&1 &
    disown || true
  '';
}
