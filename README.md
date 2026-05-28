# CYD-2432S028 Hello World

A minimal Arduino sketch that drives the 2.8" display on the **ESP32-2432S028** ("Cheap Yellow Display") board, built entirely with `arduino-cli` so nothing outside this directory is needed.

## Hardware

| Item | Detail |
|------|--------|
| Board | ESP32-2432S028 (CYD) |
| MCU | ESP32-D0WD (240 MHz, dual core) |
| Display | 2.8" 240×320 SPI — **ST7789** on most current boards (some older batches use ILI9341; see [Driver selection](#driver-selection) below) |
| Touch | XPT2046 (shares HSPI bus, CS on GPIO 33) |
| USB-serial | CH340 |

### Pin wiring (already set in `User_Setup.h`)

| Signal | GPIO |
|--------|------|
| TFT MISO | 12 |
| TFT MOSI | 13 |
| TFT SCLK | 14 |
| TFT CS | 15 |
| TFT DC | 2 |
| TFT RST | — (not connected) |
| Backlight | 21 |
| Touch CS | 33 |

## Prerequisites

- [arduino-cli](https://arduino.github.io/arduino-cli/) installed and on `$PATH`
- macOS or Linux (the Makefile uses `ls /dev/cu.*` for port detection on macOS)

No other tools or global Arduino libraries are required — everything is downloaded into `./arduino/`.

## Quick start

```bash
# 1. Download ESP32 core + TFT_eSPI library into this directory
make setup

# 2. Compile
make build

# 3. Flash  (port is auto-detected; override with PORT=/dev/cu.usbserial-XXXX)
make upload

# 4. Optional: open serial monitor
make monitor
```

## Makefile targets

| Target | Description |
|--------|-------------|
| `make setup` | Install ESP32 core and TFT_eSPI library locally (one-time) |
| `make build` | Compile the sketch |
| `make upload` | Flash the board (auto-detects `/dev/cu.usbserial-*`) |
| `make monitor` | Serial monitor at 115200 baud |
| `make ports` | List detected boards and serial ports |
| `make clean` | Delete build artifacts |
| `make distclean` | Delete everything including downloaded libraries and cores |

Override the upload speed if your CH340 handles it:

```bash
make upload UPLOAD_SPEED=921600
```

Override the port explicitly:

```bash
make upload PORT=/dev/cu.usbserial-110
```

## Project layout

```
CYD-2432S028_test/
├── sketch/
│   └── sketch.ino       # Hello World sketch
├── User_Setup.h         # TFT_eSPI board config (pins, driver, SPI speed)
├── arduino-cli.yaml     # arduino-cli config (all paths scoped to this dir)
├── Makefile
└── arduino/             # Created by `make setup` — cores, libs, build cache
```

## Driver selection

The `User_Setup.h` currently uses `ST7789_DRIVER`.  If your board shows only a 240×240 area with `ILI9341_DRIVER`, that is the symptom of an ST7789 chip; the ST7789 init explicitly programs the full 240×320 address window.  If your board shows inverted colors with `ST7789_DRIVER`, it is likely ILI9341 — switch back and add `#define TFT_INVERSION_OFF`.

After changing `User_Setup.h` always run:

```bash
make config-lib build
```

This copies the updated config into the library before recompiling.

## Troubleshooting

**Upload fails with "The chip stopped responding"**
The CH340 on CYD boards is unreliable at 921600 baud.  The Makefile defaults to 460800.  Try `make upload UPLOAD_SPEED=115200` if 460800 also fails.

**Board not detected**
Run `make ports` to list what arduino-cli sees.  On macOS the port usually appears as `/dev/cu.usbserial-*` or `/dev/cu.wchusbserial*`.  Some CYD boards need the [CH340 driver](https://www.wch-ic.com/downloads/CH341SER_MAC_ZIP.html) installed.

**Need to hold BOOT button**
A few clone CYD boards lack the auto-reset circuit.  Hold **BOOT**, press **RESET**, release **BOOT**, then run `make upload`.
