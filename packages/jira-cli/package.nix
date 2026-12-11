{
  symlinkJoin,
  makeWrapper,
  jira-cli-go,
  tokenFile ? "/run/secrets/jira_api_token",
}:
symlinkJoin {
  name = "jira-cli-go-wrapped";
  paths = [ jira-cli-go ];
  nativeBuildInputs = [ makeWrapper ];
  inherit (jira-cli-go) meta;
  postBuild = ''
    wrapProgram $out/bin/jira \
      --set-default JIRA_AUTH_TYPE bearer \
      --run 'if [ -r "${tokenFile}" ]; then export JIRA_API_TOKEN="$(< "${tokenFile}")"; fi'
  '';
}
