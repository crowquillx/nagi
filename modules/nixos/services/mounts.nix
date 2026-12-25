{ config, ... }:
{
  fileSystems = builtins.listToAttrs (
    map (mount: {
      name = mount.mountPoint;
      value = {
        inherit (mount) device fsType options;
      };
    }) config.nagi.variables.storage.mounts
  );
}
