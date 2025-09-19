# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is an ACPI (Advanced Configuration and Power Interface) event handler configuration for Linux systems. It manages hardware events like power button presses, lid open/close, brightness control, volume control, and screen toggling.

## Architecture

The system follows an event-driven architecture:

1. **Event Detection**: ACPI events are defined in `/events/` directory
   - Each file maps specific ACPI events to action scripts
   - Default handler (`events/default`) passes all unhandled events to `default.sh`

2. **Event Routing**: `default.sh` acts as the main event dispatcher
   - Parses ACPI event format: `group/action device id value`
   - Routes events to appropriate action scripts based on event type

3. **Action Scripts**: Located in `/actions/` directory
   - Each script handles a specific hardware action
   - Scripts interact directly with `/sys/class/` interfaces for hardware control

## Key Components

- **default.sh**: Main event dispatcher that routes ACPI events to appropriate handlers
- **events/**: Event configuration files mapping ACPI events to action scripts
- **actions/powerbtn.sh**: Power button handler with desktop environment detection
- **actions/lid.sh**: Lid open/close handler with brightness state preservation
- **actions/brightness.sh**: Screen brightness control (5% increments)
- **actions/volume.sh**: Audio volume control with PulseAudio/ALSA support
- **actions/screen-toggle.sh**: External display toggle functionality

## Testing ACPI Events

To test ACPI event handling:
```bash
# Monitor ACPI events (requires acpid running)
acpi_listen

# Manually trigger an event handler
/etc/acpi/actions/brightness.sh up
/etc/acpi/actions/lid.sh close
```

## Adding New Event Handlers

1. Create event configuration in `/events/` with format:
   ```
   event=<acpi_event_pattern>
   action=/etc/acpi/actions/<handler_script>.sh
   ```

2. Create corresponding action script in `/actions/`

3. For complex events, add case handling in `default.sh`