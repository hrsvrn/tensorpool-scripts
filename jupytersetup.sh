#!/bin/bash

echo "--- Installing Python packages ---"
# Upgrade pip and install libraries
pip install --upgrade pip
pip install torch torchvision jupyter notebook jupyterlab

echo "--- Generating Jupyter config ---"
# Generate the server config file
jupyter server --generate-config

# Define the config file path and password
CONFIG_FILE=$(jupyter --config-dir)/jupyter_server_config.py
PASSWORD="Harsh2110"

echo "--- Configuring Jupyter Server ---"
# Generate the hashed password
HASHED_PASSWORD=$(python -c "from jupyter_server.auth import passwd; print(passwd('$PASSWORD'))")

# Append settings to the config file
# Set the hashed password
echo "c.ServerApp.password = u'$HASHED_PASSWORD'" >> $CONFIG_FILE
# Allow connections from any IP address
echo "c.ServerApp.ip = '0.0.0.0'" >> $CONFIG_FILE
# Allow remote access
echo "c.ServerApp.allow_remote_access = True" >> $CONFIG_FILE
# Do not open a browser on the server
echo "c.ServerApp.open_browser = False" >> $CONFIG_FILE

echo "--- Setup Complete! ---"
echo "Jupyter server is configured."
echo "Password is set to: $PASSWORD"
echo "You can now start your server by running: jupyter lab"
