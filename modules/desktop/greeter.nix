{
  flake.nixosModules.greeter =
    { pkgs, workstationUser, ... }:
    let
      colors = (builtins.fromJSON (builtins.readFile ../../assets/themes/kanagawa-paper.json)).dark;
    in
    {
      services.displayManager.noctalia-greeter = {
        enable = true;
        cursorTheme.package = pkgs.adwaita-icon-theme;
        settings = {
          session.default = "Niri";
          user.default = workstationUser;
          keyboard.layout = "us";
          cursor.size = 24;
          appearance = {
            scheme = "Synced";
            password_style = "default";
            theme_mode = "dark";
            wallpaper = {
              path = "${../../assets/wallpapers/default.jpg}";
              fill_mode = "crop";
            };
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
