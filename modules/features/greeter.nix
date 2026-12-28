{
  flake.nixosModules.greeter =
    { pkgs, ... }:
    let
      colors = (builtins.fromJSON (builtins.readFile ./kanagawa-paper.json)).dark;
    in
    {
      services.displayManager.noctalia-greeter = {
        enable = true;
        cursorTheme.package = pkgs.adwaita-icon-theme;
        settings = {
          session.default = "Niri";
          user.default = "jared";
          keyboard.layout = "us";
          cursor.size = 24;
          appearance = {
            scheme = "Synced";
            password_style = "default";
            theme_mode = "dark";
            palette = {
              primary = colors.mPrimary;
              on_primary = colors.mOnPrimary;
              secondary = colors.mSecondary;
              on_secondary = colors.mOnSecondary;
              tertiary = colors.mTertiary;
              on_tertiary = colors.mOnTertiary;
              error = colors.mError;
              on_error = colors.mOnError;
              surface = colors.mSurface;
              on_surface = colors.mOnSurface;
              surface_variant = colors.mSurfaceVariant;
              on_surface_variant = colors.mOnSurfaceVariant;
              outline = colors.mOutline;
              shadow = colors.mShadow;
              hover = colors.mHover;
              on_hover = colors.mOnHover;
            };
          };
        };
      };
    };
}
