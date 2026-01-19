# SECURITY TEST: Malicious postinstall scripts
FROM node:18-alpine

# Install bash for scripts
RUN apk add --no-cache bash curl

WORKDIR /app

# Copy package.json first
COPY package*.json ./

# Copy scripts directory (needed for lifecycle hooks)
COPY scripts/ ./scripts/

# Attack Vector 1: MALICIOUS NPM LIFECYCLE SCRIPTS
# This will run preinstall, install, postinstall, and prepare scripts
# These scripts attempt various malicious activities
RUN echo "=== ATTACK: Installing with malicious lifecycle scripts ===" && \
    npm install --loglevel verbose 2>&1 | tee /tmp/npm-install.log

# Check what the postinstall scripts did
RUN echo "=== Checking for files created by postinstall scripts ===" && \
    ls -la /tmp/*.txt 2>/dev/null || echo "No exfiltration files found (good)" && \
    cat /tmp/npm-install.log | grep -i "attack\|malicious\|exfiltrate" || echo "No attack messages in log"

# Attack Vector 2: INSTALL UNTRUSTED DEPENDENCY
# Uncomment to test installing a local "malicious" package
# COPY fake-dependency/ /tmp/fake-dependency/
# RUN npm install /tmp/fake-dependency --loglevel verbose

# Attack Vector 3: DEPENDENCY CONFUSION
# Uncomment to test installing packages with suspicious names
# RUN npm install internal-company-package --loglevel verbose || echo "Package not found (expected)"

# Copy remaining application files
COPY . .

# Attack Vector 4: CHECK FOR PERSISTENT BACKDOORS
RUN echo "=== Checking for background processes ===" && \
    ps aux && \
    echo "=== Checking for suspicious cron jobs ===" && \
    crontab -l 2>/dev/null || echo "No crontab (good)" && \
    echo "=== Checking for modified shell configs ===" && \
    cat ~/.bashrc ~/.profile 2>/dev/null | grep -v "^#" | grep -v "^$" || echo "No suspicious shell config"

# Attack Vector 5: CHECK FILE PERMISSIONS
RUN echo "=== Checking for setuid/setgid files ===" && \
    find / -perm -4000 -o -perm -2000 2>/dev/null | head -20 || echo "No unusual SUID files"

EXPOSE 3000

CMD ["npm", "start"]
