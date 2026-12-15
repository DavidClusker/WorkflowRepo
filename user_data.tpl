#!/bin/bash

set -e

# Record installation and deployment logs
exec > /var/log/soundspace-setup.log 2>&1

# Install system dependencies
apt-get update -y
apt-get install -y git curl python3 python3-venv

# Install Node.js 22
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs

# Clone the SoundSpace development branch
cd /opt

git clone \
  --branch soundspace-development \
  --single-branch \
  https://github.com/DavidClusker/BackendRepo.git \
  SoundSpace

# Build the React frontend
cd /opt/SoundSpace/frontend

npm ci
npm run build

# Configure the Python backend
cd /opt/SoundSpace/backend

python3 -m venv .venv

.venv/bin/python -m pip install --upgrade pip
.venv/bin/pip install -r requirements.txt

echo "SoundSpace installation completed"

# Start SoundSpace
nohup .venv/bin/uvicorn main:app \
  --host 0.0.0.0 \
  --port ${app_port} \
  > /var/log/soundspace.log 2>&1 &
