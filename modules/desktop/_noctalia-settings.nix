{
  theme = {
    mode = "dark";
    source = "custom";
    custom_palette = "custom";
    templates.builtin_ids = [
      "ghostty"
      "gtk"
    ];
  };

  bar.main = {
    position = "top";
    margin_ends = 4;
    margin_edge = 4;
    padding = 2;
    widget_spacing = 6;
    background_opacity = 0.5;
    border = "scrim";
    border_width = 2.0;
    font_scale = 0.98;
    thickness = 32;
    capsule = true;
    capsule_fill = "secondary";
    capsule_opacity = 0.25;
    start = [
      "clock"
      "sysmon"
      "temperature"
      "ram"
      "active-window"
      "media"
    ];
    center = [ "workspaces" ];
    end = [
      "tray"
      "notifications"
      "battery"
      "volume"
      "control-center"
    ];
  };

  widget = {
    control-center = {
      capsule = true;
      glyph = "adjustments-horizontal";
    };
    workspaces = {
      hide_when_empty = true;
      labels_only_when_occupied = true;
    };
    clock = {
      capsule = true;
      vertical_format = "{:%H\n%M}\n-\n{:%d\n%m}";
      tooltip_format = "{:%H:%M %a, %b %d}";
    };
    temperature = {
      type = "sysmon";
      stat = "cpu_temp";
    };
    ram = {
      type = "sysmon";
      stat = "ram_used";
    };
  };

  dock = {
    enabled = true;
    position = "bottom";
    auto_hide = true;
    reserve_space = false;
    background_opacity = 1.0;
  };

  shell.clipboard_enabled = true;
  notification = {
    enable_daemon = true;
    position = "top_right";
    background_opacity = 1.0;
    keep_dismissed_in_history = false;
  };
  osd.position = "top_right";
  lockscreen = {
    enabled = true;
    lock_before_suspend = true;
    blur_intensity = 0.0;
    tint_intensity = 0.0;
  };

  lockscreen_widgets.enabled = false;

  location.address = "Federal Way";
  weather = {
    enabled = true;
    unit = "fahrenheit";
  };

  wallpaper = {
    enabled = true;
    default.path = "${../../assets/wallpapers/default.jpg}";
    fill_mode = "crop";
    transition_duration = 1500;
    transition = [
      "fade"
      "disc"
      "stripes"
      "wipe"
      "pixel"
      "honeycomb"
    ];
    transition_on_startup = true;
    edge_smoothness = 0.05;
    automation = {
      enabled = false;
      interval_seconds = 300;
      order = "random";
    };
  };

  # With no output selector, widgets follow the first usable display.
  desktop_widgets = {
    enabled = false;
    grid = {
      cell_size = 16;
      major_interval = 4;
      visible = true;
    };
    widget_order = [
      "visualizer"
    ];
    widget = {
      visualizer = {
        type = "audio_visualizer";
        cx = 1280.0;
        cy = 1239.0;
        box_width = 2544.0;
        box_height = 400.0;
        settings = {
          background = false;
          show_when_idle = true;
        };
      };
    };
  };
}
