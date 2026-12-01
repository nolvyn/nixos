{ den, ... }:
{
  # Headless AI CLI toolchain without Electron desktop apps or local-desktop bridge services.
  den.aspects.ai.provides.cli = {
    includes = with den.aspects.ai; [
      antigravity
      claudeCli
      codexCli
      general
      grokCli
      muse
      opencode
    ];
  };
}
