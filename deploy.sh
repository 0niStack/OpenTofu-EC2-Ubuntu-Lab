#!/usr/bin/env bash
set -euo pipefail

# Configuration
REPO_URL="https://github.com/0niStack/OpenTofu-EC2-Ubuntu-Lab"
REPO_DIR="OpenTofu-EC2-Ubuntu-Lab"
SSH_DIR="$HOME/.ssh"
SSH_PUBLIC_KEY=""

echo "======================================"
echo " OpenTofu EC2 Ubuntu Lab Deployment"
echo "======================================"

# 1. Clone repository
if [[ -d "$REPO_DIR/.git" ]]; then
    echo "[INFO] Repository already exists. Skipping clone."
elif [[ -e "$REPO_DIR" ]]; then
    echo "[ERROR] $REPO_DIR exists but is not a Git repository."
    exit 1
else
    echo "[INFO] Cloning repository..."
    git clone "$REPO_URL"
fi

# 2. Change directory
cd "$REPO_DIR"

# 3. Ensure SSH directory exists
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# 4. Detect existing SSH public key
echo
echo "[INFO] Detecting SSH public key..."

for key in "$SSH_DIR/id_ed25519.pub" "$SSH_DIR/id_rsa.pub"; do
    if [[ -f "$key" ]] && ssh-keygen -l -f "$key" >/dev/null 2>&1; then
        SSH_PUBLIC_KEY="$key"
        break
    fi
done

# 5. Generate a key if none exists
if [[ -z "$SSH_PUBLIC_KEY" ]]; then
    echo "[INFO] No valid Ed25519 or RSA public key found."

    if [[ -f "$SSH_DIR/id_ed25519" ]]; then
        echo "[ERROR] Private Ed25519 key exists but its public key is missing or invalid."
        echo "[INFO] Restore the public key before continuing."
        exit 1
    fi

    echo "[INFO] Generating a new Ed25519 SSH key..."

    ssh-keygen -t ed25519 -C "aws-client" -f "$SSH_DIR/id_ed25519"

    SSH_PUBLIC_KEY="$SSH_DIR/id_ed25519.pub"
fi

# 6. Validate SSH public key
if ! ssh-keygen -l -f "$SSH_PUBLIC_KEY" >/dev/null 2>&1; then
    echo "[ERROR] Invalid SSH public key."
    exit 1
fi

echo "[INFO] SSH public key validated."
echo "[INFO] Using: $SSH_PUBLIC_KEY"

# 7. Prepare Terraform variables
if [[ ! -f terraform.tfvars ]]; then
    if [[ ! -f terraform.tfvars.example ]]; then
        echo "[ERROR] terraform.tfvars.example not found."
        exit 1
    fi

    cp terraform.tfvars.example terraform.tfvars
    echo "[INFO] Created terraform.tfvars"
fi

# 8. Install prerequisites
echo
echo "[INFO] Running main.sh..."
chmod +x main.sh
./main.sh

# 9. Initialize OpenTofu
echo
echo "[INFO] Initializing OpenTofu..."
tofu init

# 10. Deploy EC2 instances
echo
echo "[INFO] Deploying EC2 instances..."
tofu apply --auto-approve

echo
echo "======================================"
echo " Deployment completed successfully!"
echo "======================================"
