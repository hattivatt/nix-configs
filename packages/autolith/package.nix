{
  pkgs,
  lib,
  tokenFile ? "/run/secrets/agents/opencode",
}:
let
  version = "0.77.5";
  platform = "x86_64-linux";
  release = "v${version}";
  releaseName = "${release}-${platform}";

  releaseTree = pkgs.stdenv.mkDerivation {
    pname = "autolith-release";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/lambda-symbolics/autolith/releases/download/${release}/autolith-${release}-${platform}.tar.gz";
      hash = "sha256-RuLIahHnWKp8oGKr8Mmo+wL2Sm0l3grC0UL1T9R7CK4=";
    };

    sourceRoot = "autolith-${release}-${platform}";

    dontStrip = true;
    dontAutoPatchelf = true;

    nativeBuildInputs = [
      pkgs.autoPatchelfHook
      pkgs.makeWrapper
    ];

    buildInputs = [
      pkgs.glibc
      pkgs.zlib
      pkgs.zstd
      pkgs.openssl
      pkgs.libgcc
    ];

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/releases/${releaseName}" "$out/bin"
      cp -r . "$out/releases/${releaseName}/"
      chmod -R u+w "$out/releases/${releaseName}"
      ln -s "releases/${releaseName}" "$out/current"
      ln -s ../current/bin/autolith "$out/bin/autolith"
      runHook postInstall
    '';

    postFixup = ''
      autoPatchelf \
        "$out/releases/${releaseName}/runtime" \
        "$out/releases/${releaseName}/lib/libcolorlisp-tree-sitter.so" \
        "$out/releases/${releaseName}/lib/libfff_c.so" \
        "$out/releases/${releaseName}/libexec/cl-exec-sandbox-helper" \
        "$out/releases/${releaseName}/libexec/cl-exec-sandbox-process-group"

      wrapProgram "$out/releases/${releaseName}/bin/autolith" \
        --set AUTOLITH_NO_UPDATE_CHECK 1
    '';
  };

  runScript = pkgs.writeShellScript "autolith-run" ''
    export CL_EXEC_SANDBOX_BWRAP=/usr/bin/bwrap
    export CL_EXEC_SANDBOX_PROCESS_GROUP_HELPER='${releaseTree}/releases/${releaseName}/libexec/cl-exec-sandbox-process-group'
    export CL_EXEC_SANDBOX_HELPER='${releaseTree}/releases/${releaseName}/libexec/cl-exec-sandbox-helper'
    exec '${releaseTree}/bin/autolith' "$@"
  '';

  fhsEnv = pkgs.buildFHSEnv {
    pname = "autolith";
    inherit version;

    targetPkgs =
      ps: with ps; [
        coreutils
        git
        bubblewrap
        openssl
        procps
      ];

    runScript = "${runScript}";

    meta = {
      description = "Live, self-modifying Common Lisp AI agent (binary release, FHS)";
      homepage = "https://github.com/lambda-symbolics/autolith";
      changelog = "https://github.com/lambda-symbolics/autolith/releases/tag/${release}";
      license = lib.licenses.isc;
      platforms = lib.platforms.linux;
      mainProgram = "autolith";
    };
  };
in
pkgs.symlinkJoin {
  name = "autolith-wrapped-${version}";
  paths = [ fhsEnv ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  inherit (fhsEnv) meta;
  postBuild = ''
    wrapProgram $out/bin/autolith \
      --run 'if [ -z "''${OPENCODE_API_KEY:-}" ] && [ -r "${tokenFile}" ]; then export OPENCODE_API_KEY="$(< "${tokenFile}")"; fi'
  '';
}
