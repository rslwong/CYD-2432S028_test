# Makefile for CYD-2432S028 hello world
#
# Everything (config, cores, libraries, build cache) is kept inside this
# directory so nothing outside the project is touched.

PROJECT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
ARDUINO_CLI := arduino-cli
CONFIG      := $(PROJECT_DIR)/arduino-cli.yaml
ACLI        := $(ARDUINO_CLI) --config-file $(CONFIG)

# UploadSpeed is set conservatively: the CH340 on CYD boards is unreliable
# at 921600. Override on the command line if your adapter handles more.
UPLOAD_SPEED ?= 460800
FQBN         := esp32:esp32:esp32:UploadSpeed=$(UPLOAD_SPEED)
SKETCH       := $(PROJECT_DIR)/sketch
BUILD_DIR   := $(PROJECT_DIR)/build
LIB_DIR     := $(PROJECT_DIR)/arduino/user/libraries
TFT_LIB_DIR := $(LIB_DIR)/TFT_eSPI
USER_SETUP  := $(PROJECT_DIR)/User_Setup.h

# Auto-detect a likely serial port on macOS; override with `make PORT=/dev/...`
PORT ?= $(shell ls /dev/cu.usbserial-* /dev/cu.SLAB_USBtoUART /dev/cu.wchusbserial* 2>/dev/null | head -n1)

.PHONY: all setup core lib config-lib build upload monitor clean distclean ports help

all: build

help:
	@echo "Targets:"
	@echo "  setup     - install ESP32 core and TFT_eSPI library locally"
	@echo "  build     - compile the sketch"
	@echo "  upload    - flash the board (PORT=/dev/cu.usbserial-XXXX)"
	@echo "  monitor   - open serial monitor at 115200"
	@echo "  ports     - list available serial ports"
	@echo "  clean     - remove build artifacts"
	@echo "  distclean - remove everything (libs, cores, build)"

setup: core lib config-lib

core:
	$(ACLI) core update-index
	$(ACLI) core install esp32:esp32

lib:
	$(ACLI) lib install "TFT_eSPI"

# TFT_eSPI is configured through User_Setup.h inside the library folder.
# Copy our board-specific config over the default one after install.
config-lib:
	@if [ ! -d "$(TFT_LIB_DIR)" ]; then \
	  echo "TFT_eSPI not installed yet. Run 'make setup' first."; exit 1; \
	fi
	@echo "Installing CYD-2432S028 User_Setup.h into $(TFT_LIB_DIR)"
	cp "$(USER_SETUP)" "$(TFT_LIB_DIR)/User_Setup.h"

build:
	$(ACLI) compile \
	  --fqbn $(FQBN) \
	  --build-path $(BUILD_DIR) \
	  $(SKETCH)

upload:
	@if [ -z "$(PORT)" ]; then \
	  echo "No serial port found. Set one explicitly: make upload PORT=/dev/cu.usbserial-XXXX"; \
	  exit 1; \
	fi
	$(ACLI) upload \
	  --fqbn $(FQBN) \
	  --port $(PORT) \
	  --input-dir $(BUILD_DIR) \
	  $(SKETCH)

monitor:
	@if [ -z "$(PORT)" ]; then \
	  echo "No serial port found. Set one explicitly: make monitor PORT=/dev/cu.usbserial-XXXX"; \
	  exit 1; \
	fi
	$(ACLI) monitor --port $(PORT) --config baudrate=115200

ports:
	$(ACLI) board list

clean:
	rm -rf $(BUILD_DIR)

distclean: clean
	rm -rf $(PROJECT_DIR)/arduino
