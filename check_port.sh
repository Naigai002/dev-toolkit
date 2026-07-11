#!/bin/bash
# Check if a port is in use
if [ -z "$1" ]; then
  echo "Usage: $0 <port>"
  exit 1
fi
lsof -i ":$1" 2>/dev/null || echo "Port $1 is free"