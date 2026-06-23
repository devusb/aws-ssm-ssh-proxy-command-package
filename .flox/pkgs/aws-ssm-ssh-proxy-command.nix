{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  bashNonInteractive,
  awscli2,
  ssm-session-manager-plugin,
  coreutils,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "aws-ssm-ssh-proxy-command";
  version = "1.2.2";

  src = fetchFromGitHub {
    owner = "qoomon";
    repo = "aws-ssm-ssh-proxy-command";
    rev = "v${finalAttrs.version}";
    hash = "sha256-cy8vNWa4ikKL5RJ4ZiN7PK8AjuWPnxGNUmgS+v3Wj6Q=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 aws-ssm-ssh-proxy-command.sh \
      $out/bin/aws-ssm-ssh-proxy-command
    substituteInPlace $out/bin/aws-ssm-ssh-proxy-command \
      --replace-fail '#!/usr/bin/env sh' '#!${lib.getExe bashNonInteractive}'
    wrapProgram $out/bin/aws-ssm-ssh-proxy-command \
      --prefix PATH : ${lib.makeBinPath [ awscli2 ssm-session-manager-plugin coreutils ]}

    runHook postInstall
  '';

  meta = {
    description = "SSH ProxyCommand that connects to EC2 instances over AWS SSM";
    homepage = "https://github.com/qoomon/aws-ssm-ssh-proxy-command";
    license = lib.licenses.mit;
    mainProgram = "aws-ssm-ssh-proxy-command";
    platforms = lib.platforms.unix;
  };
})
