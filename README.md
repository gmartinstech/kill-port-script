# Kill Port Script

A bash script to kill any process running on a specified port.

## Description

This script finds and kills any process running on a specified port. It uses multiple methods to find processes associated with a port (lsof, netstat, ss) to ensure compatibility across different systems and configurations.

## Usage

```bash
./kill_port.sh <port_number>
```

### Example:
```bash
./kill_port.sh 3000
```

This will find any process running on port 3000 and attempt to kill it gracefully. If the graceful kill fails, it will use SIGKILL to force terminate the process.

## Features

- Validates that the port number is a positive integer between 1 and 65535
- Uses multiple methods to find processes on a port for better reliability
- Attempts graceful kill first, then force kill if needed
- Handles multiple processes running on the same port
- Provides detailed output about the operations being performed

## Requirements

- bash
- lsof (usually pre-installed)
- netstat (usually part of net-tools package)
- ss (usually part of iproute2 package)

## License

MIT