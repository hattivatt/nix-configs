{
  pkgs,
  lib,
  tokenFile ? "/run/secrets/gitlab_token",
  gitlabHost ? null,
  gitlabHostFile ? null,
}:
let
  wrapArgs = [
    "--set-default GLAB_CHECK_UPDATE false"
    "--set-default GLAB_SEND_TELEMETRY false"
  ]
  ++ lib.optionals (gitlabHost != null) [
    "--set-default GITLAB_HOST ${lib.escapeShellArg gitlabHost}"
  ]
  ++ lib.optionals (gitlabHostFile != null) [
    ''--run 'if [ -z "''${GITLAB_HOST:-}" ] && [ -r "${gitlabHostFile}" ]; then export GITLAB_HOST="$(< "${gitlabHostFile}")"; fi' ''
  ]
  ++ [
    ''--run 'if [ -z "''${GITLAB_TOKEN:-}" ] && [ -r "${tokenFile}" ]; then export GITLAB_TOKEN="$(< "${tokenFile}")"; fi' ''
  ];
in
pkgs.symlinkJoin {
  name = "glab-wrapped";
  paths = [ pkgs.glab ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  inherit (pkgs.glab) meta;
  postBuild = ''
    wrapProgram $out/bin/glab \
      ${lib.concatStringsSep " \\\n      " wrapArgs}
  '';
}
