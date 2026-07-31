#!/bin/bash

echo "Stopping Discovery app..."
systemctl stop discovery.service

echo "Starting Manufacturing Software..."
cd /opt/manufacturing_sw
python3 -m manufacturing_ui

echo "Manufacturing Software exited."

