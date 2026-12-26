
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
echo "Paste your SSH public key:"
read -r -p "> " SSH_KEY

if [[ ! "$SSH_KEY" =~ ^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp[0-9]+) ]]; then
    echo "[ERROR] Invalid SSH public key format."
    exit 1
fi

# 5. Write public key
echo "$SSH_KEY" > "$SSH_PUBLIC_KEY"
chmod 644 "$SSH_PUBLIC_KEY"

echo "[INFO] SSH public key saved to $SSH_PUBLIC_KEY"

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
