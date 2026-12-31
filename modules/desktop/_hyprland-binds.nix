{
  lib,
  lua,
  noctalia,
  terminal,
  browser,
  screenshot,
}:
let
  exec = command: "hl.dsp.exec_cmd(${lua command})";
  msg = command: exec "${noctalia} msg ${command}";

  # Focus and move use the same target with different modifiers.
  navigate = key: target: {
    "SUPER + ${key}" = "hl.dsp.focus(${lua target})";
    "SUPER + CTRL + ${key}" = "hl.dsp.window.move(${lua target})";
  };
  directions = {
    H = "left";
    J = "down";
    K = "up";
    L = "right";
  };
  directionKeys =
    key: direction:
    navigate key { inherit direction; }
    // navigate "SHIFT + ${key}" { monitor = lib.substring 0 1 direction; };
  directionBinds = lib.mergeAttrsList (
    lib.mapAttrsToList (
      letter: direction: directionKeys letter direction // directionKeys direction direction
    ) directions
  );

  workspaceBinds = lib.mergeAttrsList (
    map (workspace: navigate (toString workspace) { inherit workspace; }) (lib.range 1 5)
    ++ map (key: navigate key { workspace = "+1"; }) [
      "U"
      "Page_Down"
      "mouse_down"
    ]
    ++ map (key: navigate key { workspace = "-1"; }) [
      "I"
      "Page_Up"
      "mouse_up"
    ]
  );

  bindings = {
    "SUPER + Return" = exec terminal;
    "SUPER + B" = exec browser;
    "SUPER + Q" = "hl.dsp.window.close()";
    "SUPER + Space" = msg "panel-toggle launcher";
    "SUPER + ALT + L" = msg "session lock";
    "SUPER + SHIFT + E" = msg "panel-toggle session";
    "SUPER + N" = msg "panel-toggle control-center notifications";
    "SUPER + V" = msg "panel-toggle clipboard";
    "SUPER + F" = ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'';
    "SUPER + C" = ''hl.dsp.window.fullscreen({ mode = "maximized" })'';
    "SUPER + Tab" = ''hl.dsp.focus({ workspace = "previous" })'';

    Print = exec "${screenshot} copysave area";
    "CTRL + Print" = exec "${screenshot} copysave output";
    "ALT + Print" = exec "${screenshot} copysave active";

    XF86AudioPlay = msg "media toggle";
    XF86AudioNext = msg "media next";
    XF86AudioPrev = msg "media previous";
    XF86AudioMute = msg "volume-mute";
  }
  // directionBinds
  // workspaceBinds
  // navigate "mouse_left" { direction = "left"; }
  // navigate "mouse_right" { direction = "right"; }
  // navigate "SHIFT + mouse_up" { direction = "left"; }
  // navigate "SHIFT + mouse_down" { direction = "right"; };

  repeating = {
    XF86AudioRaiseVolume = msg "volume-up";
    XF86AudioLowerVolume = msg "volume-down";
    XF86MonBrightnessUp = msg "brightness-up";
    XF86MonBrightnessDown = msg "brightness-down";
  };
in
lib.concatStringsSep "\n" (
  lib.mapAttrsToList (key: action: "hl.bind(${lua key}, ${action})") bindings
  ++ lib.mapAttrsToList (
    key: action: "hl.bind(${lua key}, ${action}, { repeating = true })"
  ) repeating
)
