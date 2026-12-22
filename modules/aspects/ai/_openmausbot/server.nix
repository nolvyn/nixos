{
  buildNpmPackage,
  fetchurl,
  lib,
  nodejs_24,
}:

buildNpmPackage (finalAttrs: {
  pname = "openmausbot-server";
  inherit (import ./release.nix) version;

  # Official npm package, as `npm install openmausbot` gets it; the hash is the registry's integrity.
  src = fetchurl {
    url = "https://registry.npmjs.org/openmausbot/-/openmausbot-${finalAttrs.version}.tgz";
    hash = "sha512-WuQetCFVf2IdVVmIyFLvfC0LutnNK24GJV+DfOEu90/t5wUH+fK5igKaOby9hGJcSk54275898Ss9M66yjok8Q==";
  };

  # The tarball has no lockfile. ./package-lock.json is npm's lockfile for its package.json, cut to the x86_64
  # glibc Linux platform packages (the agent SDK alone ships a ~300 MB binary per platform). Regenerate it and
  # npmDepsHash on every bump: docs/openmausbot-server.md. Native files stay byte-identical to npm's: the Node
  # addons load in this Node; the bundled agent-SDK and Cursor executables need nix-ld, as in an npm install.
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';
  npmDepsHash = "sha256-YIAW5f+S/dFf8D5AlyRiHptdQf1pIuu8Zk//6Hep9I8=";

  nodejs = nodejs_24;
  dontNpmBuild = true;
  passthru.nodejs = nodejs_24;

  meta = {
    description = "Headless OpenMausBot server";
    homepage = "https://github.com/milind-soni/OpenMausBot";
    changelog = "https://github.com/milind-soni/OpenMausBot/releases/tag/v${finalAttrs.version}";
    # Apache-2.0 server; its dependencies include proprietary SDKs (Claude Agent SDK, Cursor SDK).
    license = with lib.licenses; [
      asl20
      unfree
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "openmausbot";
    platforms = [ "x86_64-linux" ];
  };
})
