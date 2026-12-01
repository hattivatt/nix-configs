{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage {
  pname = "hyprland-autoname-workspaces";
  version = "1.2.0-unstable-2026-09-28";

  src = fetchFromGitHub {
    owner = "hyprland-community";
    repo = "hyprland-autoname-workspaces";
    rev = "d2a2ee4706e818d2a8d7b789bea2490f4aaef4e2";
    hash = "sha256-PU7Pl+GyzxrmMiPAOua4+M3hD7pt1WyxEgvHHsrhJNE=";
  };

  cargoHash = "sha256-Ez47Kh2cJj6mdd7+oPQXzwcjzKCRHlbc4NIoYevHZGU=";

  preBuild = ''
    vendorDir="$NIX_BUILD_TOP/$name-vendor"
    crateDir="$vendorDir/source-registry-0/hyprland-0.4.0-beta.3"
    if [ -L "$crateDir" ]; then
      realCrateDir="$(readlink -f "$crateDir")"
      rm "$crateDir"
      cp -r --no-preserve=mode "$realCrateDir" "$crateDir"
    fi
    substituteInPlace "$crateDir/src/data/regular.rs" \
      --replace-fail "    pub id: WorkspaceId," '    #[serde(default = "default_workspace_id")]
    pub id: WorkspaceId,'
    printf '\nfn default_workspace_id() -> WorkspaceId { -99 }\n' >> "$crateDir/src/data/regular.rs"
  '';

  doCheck = false;

  meta = {
    description = "Automatically rename workspaces with icons of started applications";
    homepage = "https://github.com/hyprland-community/hyprland-autoname-workspaces";
    license = lib.licenses.isc;
    mainProgram = "hyprland-autoname-workspaces";
    platforms = lib.platforms.linux;
  };
}
