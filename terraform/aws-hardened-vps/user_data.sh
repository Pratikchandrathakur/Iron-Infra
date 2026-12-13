#!/bin/bash
# First-boot baseline. Full hardening is applied by the Ansible role in ../../ansible.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get upgrade -y
apt-get install -y unattended-upgrades
dpkg-reconfigure -f noninteractive unattended-upgrades
