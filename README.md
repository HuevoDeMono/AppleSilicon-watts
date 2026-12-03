# AppleSilicon-watts

A bar widget for the Omarchy bar that shows live power draw read from
[`lm_sensors`](https://github.com/lm-sensors/lm-sensors). On an Apple Silicon
MacBook running Omarchy Linux it reads the `macsmc_battery` chip and shows the
battery's charge/discharge power; any hwmon chip that reports a `powerN` line
works too.

It is the bar form of:

```bash
while true; do
  printf "\r%s" "$(sensors macsmc_battery-isa-0000 | grep power1 | awk '{print $2" W"}')"
  sleep 5
done
```

The label shows the reading exactly as `sensors` reports it, so on a MacBook it
is negative while discharging and positive while charging. It refreshes every 5
seconds; left-click refreshes immediately and hovering shows a tooltip.

![Battery watts on the Omarchy bar](preview.png)

## Requirements

- Omarchy 4.5 / 4.6+
- `lm_sensors` installed, with a chip that reports a `powerN` reading
- Default chip: `macsmc_battery-isa-0000` (Apple Silicon MacBook, Asahi Linux)

Find your chip by running `sensors` and looking for a `power1:` line; the chip
name is the heading above it (for example `macsmc_battery-isa-0000` or
`coretemp-isa-0000`).

## Install

```bash
omarchy plugin add https://github.com/HuevoDeMono/AppleSilicon-watts.git --enable
```

`--enable` asks where to put the widget; pick a section such as `centerEnd`.
To place it later:

```bash
omarchy bar put AppleSilicon-watts --section centerEnd
```

## Usage

- The bar shows `-4.75 W`, `12.03 W`, and so on.
- Left-click samples immediately instead of waiting for the next tick.
- The widget hides itself until it has a valid reading, and on vertical bars.

## Configure

```bash
# Sample every 10 seconds instead of 5 (1-300)
omarchy bar set AppleSilicon-watts intervalSec 10

# Read a different hwmon chip
omarchy bar set AppleSilicon-watts chip coretemp-isa-0000
```

| Key | Default | Meaning |
|-----|---------|---------|
| `chip` | `macsmc_battery-isa-0000` | hwmon chip name passed to `sensors` |
| `intervalSec` | `5` | Sample interval in seconds, 1-300 |

## How it works

Every `intervalSec` the widget runs `sensors <chip>` and parses the first
`powerN` line (`power1` is preferred). It does not use a shell, does not touch
the network, and needs no privileges. If `sensors` fails, the last good reading
stays on the bar.

## Remove

```bash
omarchy plugin disable AppleSilicon-watts
omarchy plugin remove AppleSilicon-watts
```

## License

MIT. See [LICENSE](LICENSE).
