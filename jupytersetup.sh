#!/bin/bash
set -e  # Exit on any error

echo "--- Installing Python packages ---"
pip install --upgrade pip
pip install torch torchvision jupyter notebook jupyterlab

echo "--- Generating Jupyter config ---"
jupyter server --generate-config

CONFIG_FILE=$(jupyter --config-dir)/jupyter_server_config.py

# Check if config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: Config file not created at $CONFIG_FILE"
    exit 1
fi

# Prompt for password securely instead of hardcoding
read -sp "Enter password for Jupyter: " PASSWORD
echo
read -sp "Confirm password: " PASSWORD_CONFIRM
echo

if [ "$PASSWORD" != "$PASSWORD_CONFIRM" ]; then
    echo "Passwords don't match!"
    exit 1
fi

echo "--- Configuring Jupyter Server ---"
HASHED_PASSWORD=$(python3 -c "from jupyter_server.auth import passwd; print(passwd('$PASSWORD'))")

# Backup existing config
cp "$CONFIG_FILE" "${CONFIG_FILE}.backup"

# Use a more robust method to set config (avoiding duplicates)
cat >> "$CONFIG_FILE" << EOF

# Custom configuration added by setup script
c.ServerApp.password = u'$HASHED_PASSWORD'
c.ServerApp.ip = '0.0.0.0'
c.ServerApp.allow_remote_access = True
c.ServerApp.open_browser = False
c.ServerApp.port = 8888
EOF

echo "--- Setup Complete! ---"
echo "Jupyter server is configured."
echo "Config file: $CONFIG_FILE"
echo "Backup saved to: ${CONFIG_FILE}.backup"
echo ""
echo "IMPORTANT: Ensure port 8888 is open in your firewall"
echo "You can now start your server by running: jupyter lab"
echo ""

# Optionally start jupyter lab
read -p "Start Jupyter Lab now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    jupyter lab --allow-root
fi
