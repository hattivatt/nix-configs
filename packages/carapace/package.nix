{ pkgs, ... }:
pkgs.carapace.overrideAttrs (old: {
  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.unzip ];
  preBuild = ''
    bridge_dir=$(mktemp -d)
    unzip -q ${pkgs.carapace.goModules}/github.com/carapace-sh/carapace-bridge/@v/*.zip -d "$bridge_dir"
    bridge_src=$(echo "$bridge_dir"/github.com/carapace-sh/carapace-bridge@*)
    patch -p1 -d "$bridge_src" < ${./fish-config-path.patch}
    go mod edit -replace "github.com/carapace-sh/carapace-bridge=$bridge_src"
  ''
  + (old.preBuild or "");
})
