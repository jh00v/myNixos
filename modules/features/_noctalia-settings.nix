{
  theme = {
    mode = "dark";
    source = "custom";
    custom_palette = "custom";
    templates.builtin_ids = [
      "ghostty"
      "kitty"
      "gtk"
      "niri"
    ];
  };

  bar.main = {
    position = "left";
    margin_ends = 4;
    margin_edge = 4;
    padding = 2;
    widget_spacing = 6;
    background_opacity = 0.93;
    capsule = true;
    capsule_fill = "secondary";
    capsule_opacity = 0.5;
    start = [
      "launcher"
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
    launcher.glyph = "rocket";
    clock = {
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

  location.address = "Federal Way";
  weather = {
    enabled = true;
    unit = "fahrenheit";
  };

  wallpaper = {
    enabled = true;
    directory = "/home/jared/Pictures/Wallpapers";
    default.path = "/home/jared/Pictures/Wallpapers/wallhaven_po7m99.jpg";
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
    enabled = true;
    widget_order = [
      "visualizer"
      "clock"
      "cpu"
    ];
    widget = {
      visualizer = {
        type = "audio_visualizer";
        cx = 664.0;
        cy = 1075.0;
        box_width = 320.0;
        box_height = 72.0;
        settings = {
          background = false;
          show_when_idle = true;
        };
      };
      clock = {
        type = "clock";
        cx = 210.0;
        cy = 150.0;
        box_width = 290.0;
        box_height = 290.0;
        settings = {
          clock_style = "analog";
          color = "error";
          background = false;
        };
      };
      cpu = {
        type = "sysmon";
        cx = 2400.0;
        cy = 90.0;
        box_width = 216.0;
        box_height = 120.0;
        settings = {
          stat = "cpu_usage";
          background = false;
        };
      };
    };
  };
}
