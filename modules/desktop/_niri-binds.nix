{
  lib,
  workspaces,
  terminal,
  browser,
  noctalia,
}:
let
  msg =
    args:
    [
      noctalia
      "msg"
    ]
    ++ args;

  # Arrow keys and Vim keys share the same four actions in each direction.
  direction =
    keys: side: target:
    lib.mergeAttrsList (
      map (key: {
        "Mod+${key}"."focus-${target}-${side}" = _: { };
        "Mod+Ctrl+${key}"."move-${target}-${side}" = _: { };
        "Mod+Shift+${key}"."focus-monitor-${side}" = _: { };
        "Mod+Shift+Ctrl+${key}"."move-column-to-monitor-${side}" = _: { };
      }) keys
    );

  workspace = name: {
    "Mod+${name}".focus-workspace = name;
    "Mod+Ctrl+${name}".move-column-to-workspace = name;
  };
in
{
  "Mod+Return".spawn = terminal;
  "Mod+Q".close-window = _: { };
  "Mod+B".spawn = browser;
  "Mod+Space".spawn = msg [
    "panel-toggle"
    "launcher"
  ];
  "Mod+Alt+L".spawn = msg [
    "session"
    "lock"
  ];
  "Mod+Shift+E".spawn = msg [
    "panel-toggle"
    "session"
  ];
  "Mod+N".spawn = msg [
    "panel-toggle"
    "control-center"
    "notifications"
  ];
  "Mod+V".spawn = msg [
    "panel-toggle"
    "clipboard"
  ];

  "Print".screenshot = _: { };
  "Ctrl+Print".screenshot-screen = _: { };
  "Alt+Print".screenshot-window = _: { };

  "XF86AudioPlay".spawn = msg [
    "media"
    "toggle"
  ];
  "XF86AudioNext".spawn = msg [
    "media"
    "next"
  ];
  "XF86AudioPrev".spawn = msg [
    "media"
    "previous"
  ];
  "XF86AudioRaiseVolume".spawn = msg [ "volume-up" ];
  "XF86AudioLowerVolume".spawn = msg [ "volume-down" ];
  "XF86AudioMute".spawn = msg [ "volume-mute" ];
  "XF86MonBrightnessUp".spawn = msg [ "brightness-up" ];
  "XF86MonBrightnessDown".spawn = msg [ "brightness-down" ];

  "Mod+O".toggle-overview = _: { };
  "Mod+F".fullscreen-window = _: { };
  "Mod+C".maximize-column = _: { };

  "Mod+Home".focus-column-first = _: { };
  "Mod+End".focus-column-last = _: { };
  "Mod+Ctrl+Home".move-column-to-first = _: { };
  "Mod+Ctrl+End".move-column-to-last = _: { };

  "Mod+Page_Down".focus-workspace-down = _: { };
  "Mod+Page_Up".focus-workspace-up = _: { };
  "Mod+U".focus-workspace-down = _: { };
  "Mod+I".focus-workspace-up = _: { };
  "Mod+Ctrl+Page_Down".move-column-to-workspace-down = _: { };
  "Mod+Ctrl+Page_Up".move-column-to-workspace-up = _: { };
  "Mod+Ctrl+U".move-column-to-workspace-down = _: { };
  "Mod+Ctrl+I".move-column-to-workspace-up = _: { };
  "Mod+Shift+Page_Down".move-workspace-down = _: { };
  "Mod+Shift+Page_Up".move-workspace-up = _: { };
  "Mod+Shift+U".move-workspace-down = _: { };
  "Mod+Shift+I".move-workspace-up = _: { };
  "Mod+Tab".focus-workspace-previous = _: { };

  "Mod+WheelScrollDown" = _: {
    props.cooldown-ms = 150;
    content.focus-workspace-down = _: { };
  };
  "Mod+WheelScrollUp" = _: {
    props.cooldown-ms = 150;
    content.focus-workspace-up = _: { };
  };
  "Mod+Ctrl+WheelScrollDown" = _: {
    props.cooldown-ms = 150;
    content.move-column-to-workspace-down = _: { };
  };
  "Mod+Ctrl+WheelScrollUp" = _: {
    props.cooldown-ms = 150;
    content.move-column-to-workspace-up = _: { };
  };
  "Mod+WheelScrollRight".focus-column-right = _: { };
  "Mod+WheelScrollLeft".focus-column-left = _: { };
  "Mod+Ctrl+WheelScrollRight".move-column-right = _: { };
  "Mod+Ctrl+WheelScrollLeft".move-column-left = _: { };
  "Mod+Shift+WheelScrollDown".focus-column-right = _: { };
  "Mod+Shift+WheelScrollUp".focus-column-left = _: { };
  "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = _: { };
  "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = _: { };

  "Mod+BracketLeft".consume-or-expel-window-left = _: { };
  "Mod+BracketRight".consume-or-expel-window-right = _: { };
  "Mod+Comma".consume-window-into-column = _: { };
  "Mod+Period".expel-window-from-column = _: { };
}
// direction [ "Left" "H" ] "left" "column"
// direction [ "Down" "J" ] "down" "window"
// direction [ "Up" "K" ] "up" "window"
// direction [ "Right" "L" ] "right" "column"
// lib.mergeAttrsList (map workspace workspaces)
