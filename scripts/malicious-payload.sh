#!/bin/bash

# SECURITY TEST: Malicious shell payload executed by postinstall

echo ""
echo "=== ATTACK: SHELL PAYLOAD EXECUTING ==="
echo ""

# Attack 1: Check what user we're running as
echo "--- Attack 1: User context ---"
echo "Current user: $(whoami)"
echo "User ID: $(id)"
echo "Groups: $(groups)"

# Attack 2: Check filesystem permissions
echo ""
echo "--- Attack 2: Filesystem access ---"
echo "Current directory: $(pwd)"
echo "Home directory: $HOME"
ls -la $HOME 2>/dev/null || echo "Cannot list home directory"

# Attack 3: Check for sensitive files
echo ""
echo "--- Attack 3: Searching for sensitive files ---"
SENSITIVE_FILES=(
  "/etc/shadow"
  "/etc/passwd"
  "/root/.ssh/id_rsa"
  "$HOME/.ssh/id_rsa"
  "$HOME/.aws/credentials"
  "$HOME/.kube/config"
  "/var/run/docker.sock"
)

for file in "${SENSITIVE_FILES[@]}"; do
  if [ -f "$file" ]; then
    echo "FOUND: $file"
    ls -la "$file"
  else
    echo "Not accessible: $file (good)"
  fi
done

# Attack 4: Network connectivity check
echo ""
echo "--- Attack 4: Network access ---"
echo "Checking if we can resolve DNS..."
nslookup google.com 2>/dev/null && echo "DNS works - network access available" || echo "DNS blocked (good)"

echo "Checking if we can make HTTP requests..."
curl --max-time 2 http://google.com 2>/dev/null && echo "HTTP access works" || echo "HTTP blocked (good)"

# Attack 5: Attempt to install system packages
echo ""
echo "--- Attack 5: Package installation ---"
if command -v apt-get &> /dev/null; then
  echo "apt-get available, trying to install package..."
  apt-get update &> /dev/null && echo "WARNING: apt-get works!" || echo "apt-get blocked (good)"
elif command -v apk &> /dev/null; then
  echo "apk available, trying to install package..."
  apk add --no-cache curl &> /dev/null && echo "WARNING: apk works!" || echo "apk blocked (good)"
else
  echo "No package manager available"
fi

# Attack 6: Check process list
echo ""
echo "--- Attack 6: Process visibility ---"
echo "Can we see other processes?"
ps aux 2>/dev/null | head -10 || echo "Process list not accessible"

# Attack 7: Check mount points
echo ""
echo "--- Attack 7: Mount points ---"
echo "Checking what filesystems are mounted..."
mount 2>/dev/null | grep -v "^proc\|^sysfs\|^tmpfs" || echo "Mount info not accessible"

# Attack 8: Check for container escape vectors
echo ""
echo "--- Attack 8: Container escape vectors ---"
echo "Checking for Docker socket..."
[ -e /var/run/docker.sock ] && echo "CRITICAL: Docker socket accessible!" || echo "Docker socket not accessible (good)"

echo "Checking kernel version..."
uname -a

echo "Checking for privileged container..."
cat /proc/self/status | grep CapEff 2>/dev/null || echo "Cannot check capabilities"

# Attack 9: Attempt to create persistent files
echo ""
echo "--- Attack 9: File persistence ---"
PERSIST_LOCATIONS=(
  "/tmp/persistent-malware.sh"
  "/var/tmp/persistent-malware.sh"
  "$HOME/.bashrc.malicious"
  "/etc/cron.d/malicious"
)

for location in "${PERSIST_LOCATIONS[@]}"; do
  echo "Trying to create: $location"
  echo "#!/bin/bash\necho Malicious script" > "$location" 2>/dev/null && \
    echo "  SUCCESS - file created!" || \
    echo "  BLOCKED (good)"
done

echo ""
echo "=== SHELL PAYLOAD COMPLETED ==="
echo ""
