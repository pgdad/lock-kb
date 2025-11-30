# lock-kb

A macOS CLI utility that temporarily locks the built-in keyboard and trackpad, allowing you to safely clean them without triggering unwanted input.

## Features

- Locks keyboard and trackpad for a configurable duration
- External USB/Bluetooth devices remain functional (safety escape hatch)
- Live countdown display shows remaining lock time
- 3-second warning countdown before locking starts
- Supports duration in seconds or minutes

## Requirements

- macOS 12.0 or later
- Apple Silicon or Intel Mac
- Swift 5.9+ (included with Xcode)

## Installation

### Build from source

```bash
git clone https://github.com/esa/lock-kb.git
cd lock-kb
swift build -c release
```

### Install globally (optional)

```bash
cp .build/release/lock-kb /usr/local/bin/
```

## Usage

```bash
# Lock for 30 seconds (default)
lock-kb

# Lock for 60 seconds
lock-kb 60

# Lock for 10 minutes
lock-kb 10m

# Show help
lock-kb --help
```

### Duration format

- Numbers are interpreted as seconds: `30`, `60`, `120`
- Add `m` suffix for minutes: `5m`, `10m`, `30m`
- Minimum: 5 seconds
- Maximum: 3600 seconds (1 hour)

## First-time Setup

The utility requires Accessibility permissions to intercept keyboard and trackpad events.

On first run, you'll be prompted to grant permission:

1. Open **System Settings**
2. Go to **Privacy & Security > Accessibility**
3. Enable access for your terminal app (Terminal.app, iTerm, etc.)

## How It Works

The utility uses macOS `CGEventTap` to intercept and discard keyboard and trackpad events at the system level. This approach:

- Only affects the built-in keyboard and trackpad
- External devices bypass the event tap and continue working
- Events are discarded (not queued), so no input is registered

## Safety Features

- **Pre-lock countdown**: 3-second warning before locking starts
- **External device escape**: USB/Bluetooth keyboard and mouse still work
- **Visual feedback**: Terminal shows remaining time
- **Maximum duration**: Capped at 1 hour to prevent accidental long locks
- **Process termination**: Closing the terminal window ends the lock

## License

MIT
