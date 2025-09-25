#!/bin/bash

# Script to kill any process running on a specified port
# Usage: ./kill_port.sh <port_number>

# Check if a port number is provided
if [ $# -ne 1 ]; then
    echo "Usage: $0 <port_number>"
    echo "Example: $0 8080"
    exit 1
fi

PORT=$1

# Validate that the input is a number
if ! [[ "$PORT" =~ ^[0-9]+$ ]]; then
    echo "Error: Port number must be a positive integer"
    exit 1
fi

# Check if the port number is in a valid range
if [ $PORT -lt 1 ] || [ $PORT -gt 65535 ]; then
    echo "Error: Port number must be between 1 and 65535"
    exit 1
fi

# Find the process ID(s) using the specified port using multiple methods
PIDS=""

# Method 1: Using lsof with -i flag (for network connections)
PIDS=$(lsof -t -i:$PORT 2>/dev/null)

# If no PIDs found, try with lsof looking for processes listening on the port
if [ -z "$PIDS" ]; then
    PIDS=$(lsof -t -i:$PORT -sTCP:LISTEN 2>/dev/null)
fi

# Method 2: Using netstat to find PIDs - Get both PID and process info
if [ -z "$PIDS" ]; then
    PIDS=$(netstat -tulpn 2>/dev/null | grep ":$PORT " | awk '{print $7}' | sed 's/\/.*//' | grep -v '-' | sort -u)
fi

# Method 3: Using ss command (modern replacement for netstat)
if [ -z "$PIDS" ]; then
    PIDS=$(ss -tuln -p 2>/dev/null | grep ":$PORT " | sed -n 's/.*pid=\([0-9]*\).*/\1/p' | sort -u)
fi

# Method 4: A more comprehensive approach with netstat
if [ -z "$PIDS" ]; then
    # Extract PIDs from the netstat output for the specified port
    PIDS=$(netstat -tulpn 2>/dev/null | grep -E "\b$PORT\b" | awk '{print $7}' | sed 's/\/.*//' | grep -v '-' | sort -u)
fi

if [ -z "$PIDS" ]; then
    echo "No process found running on port $PORT"
    exit 0
fi

# Convert PIDS to an array to handle multiple processes
PIDS_ARRAY=($PIDS)

echo "Found process(es) running on port $PORT: ${PIDS_ARRAY[*]}"

# Kill the processes
for PID in "${PIDS_ARRAY[@]}"; do
    # If we found the PID via netstat but lsof can't find the connection,
    # we'll just verify the process exists and kill it
    if kill -0 "$PID" 2>/dev/null; then
        echo "Killing process with PID: $PID (Port: $PORT)"
        kill $PID 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "Successfully killed process with PID: $PID"
            # Wait a moment to see if the process actually terminates
            sleep 1
            # Check if the process still exists
            if kill -0 "$PID" 2>/dev/null; then
                echo "Process $PID still running, trying with SIGKILL..."
                kill -9 $PID 2>/dev/null
                if [ $? -eq 0 ]; then
                    echo "Force killed process with PID: $PID"
                else
                    echo "Could not kill process with PID: $PID"
                fi
            fi
        else
            echo "Failed to kill process with PID: $PID, trying with SIGKILL..."
            kill -9 $PID 2>/dev/null
            if [ $? -eq 0 ]; then
                echo "Force killed process with PID: $PID"
            else
                echo "Could not kill process with PID: $PID"
            fi
        fi
    else
        echo "Process with PID: $PID does not exist, skipping..."
    fi
done

echo "Done."