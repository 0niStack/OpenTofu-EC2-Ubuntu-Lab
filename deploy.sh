
#!/usr/bin/env bash
set -euo pipefail

# Configuration
REPO_URL="https://github.com/0niStack/OpenTofu-EC2-Ubuntu-Lab"
REPO_DIR="OpenTofu-EC2-Ubuntu-Lab"
SSH_DIR="$HOME/.ssh"
SSH_PUBLIC_KEY="$SSH_DIR/id_ed25519.pub"

echo "======================================"
echo " OpenTofu EC2 Ubuntu Lab Deployment"
echo "======================================"

# 1. Clone repository
if [[ -d "$REPO_DIR" ]]; then
    echo "[INFO] Repository already exists. Skipping clone."
else
    echo "[INFO] Cloning repository..."
    git clone "$REPO_URL"
fi

# 2. Change directory
cd "$REPO_DIR"

# 3. Ensure SSH directory exists
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# 4. Get SSH public key
echo

if [[ -f "$SSH_PUBLIC_KEY" ]]; then
    echo "[INFO] Existing SSH public key found: $SSH_PUBLIC_KEY"
    SSH_KEY=$(cat "$SSH_PUBLIC_KEY")
else
    echo "[INFO] No existing Ed25519 public key found."
    echo
    echo "Paste your SSH public key:"
    read -r -p "> " SSH_KEY
fi

# 5. Validate SSH public key
if ! ssh-keygen -l -f <(printf '%s\n' "$SSH_KEY") >/dev/null 2>&1; then
    echo "[ERROR] Invalid SSH public key."
    exit 1
fi

# Save public key only if manually provided
if [[ ! -f "$SSH_PUBLIC_KEY" ]]; then
    printf '%s\n' "$SSH_KEY" > "$SSH_PUBLIC_KEY"
    chmod 644 "$SSH_PUBLIC_KEY"
fi

echo "[INFO] SSH public key validated."
echo "[INFO] Using SSH public key: $SSH_PUBLIC_KEY"

# 6. Prepare Terraform variables
if [[ ! -f terraform.tfvars ]]; then
    cp terraform.tfvars.example terraform.tfvars
    echo "[INFO] Created terraform.tfvars"
fi

# 7. Install prerequisites
echo
echo "[INFO] Running main.sh..."
chmod +x main.sh
./main.sh

# 8. Initialize OpenTofu
echo
echo "[INFO] Initializing OpenTofu..."
tofu init

# 9. Deploy EC2 instances
echo
echo "[INFO] Deploying EC2 instances..."
tofu apply --auto-approve

echo
echo "======================================"
echo " Deployment completed successfully!"
echo "======================================"
