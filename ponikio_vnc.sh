#!/bin/bash
set -euo pipefail

# 1. Create a new user with a password
useradd -m -s /bin/bash hivolt
echo "hivolt:Motocross1@" | chpasswd

# 2. Install and enable SSH
apt update
apt install -y openssh-server
echo "PermitRootLogin no" >> /etc/ssh/sshd_config
systemctl enable ssh
systemctl restart ssh

# 3. Set up VNC server (tightvnc)
apt install -y tightvncserver
sudo -u hivolt bash -c "echo 'Motocross1@' | vncpasswd -f > /home/hivolt/.vnc/passwd && chmod 600 /home/hivolt/.vnc/passwd"

# 4. Create VNC startup script
sudo -u hivolt mkdir -p /home/hivolt/.vnc
cat <<'EOF' > /home/hivolt/.vnc/xstartup
#!/bin/bash
xrdb $HOME/.Xresources
startplasma-x11 &
EOF
chmod +x /home/hivolt/.vnc/xstartup

# 5. Launch VNC at boot
cat <<'EOF' > /etc/systemd/system/vncserver@.service
[Unit]
Description=VNC Server for user %i
After=syslog.target network.target

[Service]
Type=forking
User=%i
ExecStart=/usr/bin/tightvncserver :1 -geometry 1280x800 -localhost
ExecStop=/usr/bin/tightvncserver -kill :1

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable vncserver@hivolt.service
systemctl start vncserver@hivolt.service
