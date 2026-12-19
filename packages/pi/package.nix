{
  symlinkJoin,
  makeWrapper,
  pi-coding-agent,
  tokenFile ? "/run/secrets/agents/opencode",
}:
symlinkJoin {
  name = "pi-wrapped";
  paths = [ pi-coding-agent ];
  nativeBuildInputs = [ makeWrapper ];
  inherit (pi-coding-agent) meta;
  postBuild = ''
    wrapProgram $out/bin/pi \
      --run 'if [ -r "${tokenFile}" ]; then export OPENCODE_API_KEY="$(< "${tokenFile}")"; fi'
  '';
}
