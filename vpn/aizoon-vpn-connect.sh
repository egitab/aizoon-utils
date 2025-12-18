#!/bin/bash

VPN_SERVER="fwto01.aizoon.it"
VPN_USER="emanuele.viale"
VPN_GROUP="aizoOn"

srand=$(cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 12 | head -n 1)
nrand=${RANDOM}

pid_file="/var/run/openconnect-${srand}.pid"
devnum=$(($nrand % 100 + 1))

# Function to disconnect VPN
disconnect_vpn() {
  if [[ -f $pid_file ]]; then
    sudo kill -SIGINT $(cat $pid_file)
    sudo rm -f $pid_file
    echo "VPN disconnected."
  fi
}

sudo touch $pid_file && sudo chmod 666 $pid_file

# Trap script exit and call disconnect_vpn
trap disconnect_vpn EXIT

echo "sudo openconnect --background --interface=tun${devnum} --pid-file=$pid_file --user=$VPN_USER --authgroup=$VPN_GROUP $VPN_SERVER"
sudo openconnect --background --interface=tun${devnum} --pid-file=$pid_file --user=$VPN_USER --authgroup=$VPN_GROUP $VPN_SERVER

# Keep the script running to maintain the VPN connection
while true; do
    sleep 60
done
