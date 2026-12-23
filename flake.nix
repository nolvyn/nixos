# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    android-cli-plugin = {
      url = "github:android/android-cli-plugin";
      flake = false;
    };
    codex-desktop-linux.url = "github:ilysenko/codex-desktop-linux";
    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "unstable";
    };
    den.url = "github:denful/den/latest";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-file.url = "github:vic/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "unstable";
    };
    impermanence.url = "github:nix-community/impermanence";
    import-tree.url = "github:denful/import-tree";
    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents-claude = {
      url = "github:numtide/llm-agents.nix/895480bbad07199382a08d0224145b3a0a3e7e60";
      inputs = {
        bun2nix.follows = "llm-agents/bun2nix";
        flake-parts.follows = "llm-agents/flake-parts";
        nixpkgs.follows = "llm-agents/nixpkgs";
        systems.follows = "llm-agents/systems";
      };
    };
    mac-app-util = {
      url = "github:mcflis/mac-app-util/d90c36aaa2b35a4fe01edb77160574d0979f74a1";
      inputs.nixpkgs.follows = "unstable";
    };
    moe-gaming = {
      url = "github:nolvyn/moe-gaming-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.follows = "stable";
    openai-plugins = {
      url = "github:openai/plugins";
      flake = false;
    };
    openbot = {
      url = "github:openbot-hub/openbot";
      inputs.nixpkgs.follows = "unstable";
    };
    paseo.url = "github:getpaseo/paseo/1c00b365c9e0b74c1580eba33d905d693125ae21";
    stable.url = "github:nixos/nixpkgs/nixos-26.11";
    stevenblack-hosts.url = "github:StevenBlack/hosts";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";
  };
}
