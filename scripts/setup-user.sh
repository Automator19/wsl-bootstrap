#!/bin/bash

# Stop execution if any command fails
set -e

USERNAME=$1
NEW_HOSTNAME=$2
DEFAULT_PASS="password"

# Check if a username was provided
if [ -z "$USERNAME" ]; then
    echo "Error: No username argument provided."
    exit 1
fi

echo "--- STARTING SETUP FOR USER: $USERNAME ---"

# 1. Detect the Admin Group
# Ubuntu/Debian uses 'sudo', RedHat/Alma uses 'wheel'
if getent group sudo > /dev/null 2>&1; then
    ADMIN_GROUP="sudo"
else
    ADMIN_GROUP="wheel"
fi

# 2. Create the User
if id "$USERNAME" &>/dev/null; then
    echo "User '$USERNAME' already exists."
else
    echo "Creating user '$USERNAME' and adding to group '$ADMIN_GROUP'..."
    useradd -m -G "$ADMIN_GROUP" -s /bin/bash "$USERNAME"
fi

# 3. Set the Password
# We use a default password to prevent the script from freezing waiting for input
echo "$USERNAME:$DEFAULT_PASS" | chpasswd
echo "Password set to: $DEFAULT_PASS"

# 4. Configure WSL to Auto-Login and set hostname
echo "Updating /etc/wsl.conf..."
cat <<EOF > /etc/wsl.conf
[user]
default=$USERNAME

[network]
hostname=$NEW_HOSTNAME
generateHosts=true

[boot]
systemd=true
EOF

echo "--- SETUP COMPLETE ---"