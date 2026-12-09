#!/bin/bash
set -e

ask_and_run() {
    local step=$1
    local script=$2
    local desc=$3

    echo ""
    echo "=== ${step}. Execute ${script} ==="
    echo "Install: ${desc}"
    while true; do
        read -r -p "[y/n]: " ans
        case "$ans" in
            [Yy]* ) bash "./${script}"; break;;
            [Nn]* ) echo "Skip"; break;;
            * ) echo "Please input y or n";;
        esac
    done
}

ask_and_run "1" "install_nvidiadriver.sh" "Nvidia graphic driver"
ask_and_run "2" "install_1st.sh" "curl, Cockpit, Webmin, fdclone, midnight commander"
ask_and_run "3" "install_nginx.sh" "nginx"
ask_and_run "4" "install_docker.sh" "Docker"

echo ""
echo "=== All setup tasks finished! ==="

echo ""
echo "=== Reboot System ==="
echo "Reboot the server now?"
while true; do
    read -r -p "[y/n]: " ans
    case "$ans" in
        [Yy]* ) echo "Rebooting..."; sudo reboot; break;;
        [Nn]* ) echo "Skip reboot."; break;;
        * ) echo "Please input y or n";;
    esac
done
