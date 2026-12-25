{
  lib,
  config,
  ...
}:
let
  v = config.nagi.variables;
  inherit (v.features.codingTools) editors;
  primaryUser = v.users.primary;
in
{
  config = lib.mkIf (editors.enable && editors.t3code.enable && editors.t3code.service.enable) {
    # The Home Manager unit is a user service. Linger keeps the user manager
    # (and t3 serve) up across logout and at boot.
    users.users.${primaryUser}.linger = true;
  };
}
