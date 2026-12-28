"""Select the fastest mode at each connected display's preferred resolution."""

import json
import subprocess


def best_mode(output):
    modes = output["modes"]
    current = output["current_mode"]
    if current is None or output.get("is_custom_mode"):
        return None

    preferred = next((mode for mode in modes if mode["is_preferred"]), modes[current])
    width, height = preferred["width"], preferred["height"]
    fastest = max(
        mode["refresh_rate"] for mode in modes
        if (mode["width"], mode["height"]) == (width, height)
    )
    if modes[current]["refresh_rate"] == fastest and all(
        modes[current][key] == preferred[key] for key in ("width", "height")
    ):
        return None
    return f"{width}x{height}@{fastest / 1000:.3f}"


def main():
    # The initial workspace snapshot and subsequent hotplug events list active outputs.
    connected = set()
    with subprocess.Popen(
        ["niri", "msg", "--json", "event-stream"], stdout=subprocess.PIPE
    ) as events:
        for line in events.stdout:
            if b'"WorkspacesChanged"' not in line:
                continue
            change = json.loads(line).get("WorkspacesChanged")
            if not change:
                continue
            active = {ws["output"] for ws in change["workspaces"] if ws["output"]}
            added = active - connected
            connected = active
            if not added:
                continue
            outputs = json.loads(subprocess.check_output(["niri", "msg", "--json", "outputs"]))
            for name in added & outputs.keys():
                mode = best_mode(outputs[name])
                if mode:
                    subprocess.run(["niri", "msg", "output", name, "mode", mode], check=True)


    raise SystemExit("Niri event stream closed")


if __name__ == "__main__":
    main()
