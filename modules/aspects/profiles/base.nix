{ den, ... }:
{
  # Keep this aspect portable and headless-safe; put GUI terminals, role-specific system integration,
  # and personal workstation apps in sibling profiles.
  den.aspects.base = {
    includes = with den.aspects; [
      fastfetch
      git
      yazi
    ];
  };
}
