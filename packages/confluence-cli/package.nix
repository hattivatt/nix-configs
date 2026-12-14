{
  lib,
  buildGoModule,
  fetchFromGitHub,
  symlinkJoin,
  makeWrapper,
  tokenFile ? "/run/secrets/confluence_api_token",
  server ? null,
  serverFile ? null,
  flavor ? "datacenter",
  readOnly ? true,
}:
let
  version = "0.25.1";

  unwrapped = buildGoModule {
    pname = "confluence-cli";
    inherit version;

    src = fetchFromGitHub {
      owner = "AngelMsger";
      repo = "confluence-cli";
      rev = "v${version}";
      hash = "sha256-EKLRbRi9GVsiuh3AY0j+3zUyuGYirQRZeeuYQaFo/4Q=";
    };

    vendorHash = "sha256-fomYjx2SU8/s26ldLFKTnkpPGnfE9nrNFLBKkuiljOE=";

    subPackages = [ "cmd/confluence-cli" ];

    ldflags = [
      "-s"
      "-w"
      "-X github.com/angelmsger/confluence-cli/pkg/constants.Version=${version}"
    ];

    meta = {
      description = "Command-line interface for Confluence Cloud and Data Center built for coding agents";
      homepage = "https://github.com/AngelMsger/confluence-cli";
      license = lib.licenses.mit;
      mainProgram = "confluence-cli";
    };
  };

  wrapArgs = [
    "--set-default CONFLUENCE_FLAVOR ${lib.escapeShellArg flavor}"
  ]
  ++ lib.optionals readOnly [
    "--set-default CONFLUENCE_CLI_READ_ONLY 1"
  ]
  ++ lib.optionals (server != null) [
    "--set-default CONFLUENCE_SERVER ${lib.escapeShellArg server}"
  ]
  ++ lib.optionals (serverFile != null) [
    ''--run 'if [ -z "''${CONFLUENCE_SERVER:-}" ] && [ -r "${serverFile}" ]; then export CONFLUENCE_SERVER="$(< "${serverFile}")"; fi' ''
  ]
  ++ [
    ''--run 'if [ -z "''${CONFLUENCE_PERSONAL_ACCESS_TOKEN:-}" ] && [ -r "${tokenFile}" ]; then export CONFLUENCE_PERSONAL_ACCESS_TOKEN="$(< "${tokenFile}")"; fi' ''
  ];
in
symlinkJoin {
  name = "confluence-cli-wrapped-${version}";
  paths = [ unwrapped ];
  nativeBuildInputs = [ makeWrapper ];
  inherit (unwrapped) meta;
  passthru = {
    inherit unwrapped;
    skill = "${unwrapped.src}/skills/confluence";
  };
  postBuild = ''
    wrapProgram $out/bin/confluence-cli \
      ${lib.concatStringsSep " \\\n      " wrapArgs}
  '';
}
