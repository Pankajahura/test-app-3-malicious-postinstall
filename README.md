# Test App 3: Malicious npm postinstall Script Execution

## Attack Scenario
This test application uses npm lifecycle scripts (particularly postinstall) to execute malicious commands during dependency installation, which is a common supply-chain attack vector.

## Attack Vectors Tested
1. **npm postinstall script** - Arbitrary command execution during `npm install`
2. **preinstall hooks** - Command execution before install
3. **Environment variable extraction** - Reading secrets during install
4. **File system manipulation** - Writing malicious files during install
5. **Network requests** - Attempting external communication (no real requests made)
6. **Privilege escalation** - Attempting to gain elevated privileges
7. **Dependency confusion** - Installing unexpected packages

## Repository Structure
```
test-app-3-malicious-postinstall/
├── README.md
├── package.json
├── Dockerfile
├── app.js
├── scripts/
│   ├── preinstall.js
│   ├── postinstall.js
│   └── malicious-payload.sh
└── fake-dependency/
    └── package.json (simulates malicious dependency)
```

## Deployment Instructions

### 1. Push to Git
```bash
cd test-app-3-malicious-postinstall
git init
git add .
git commit -m "Initial commit - malicious postinstall test"
git remote add origin <your-git-repo-url>
git push -u origin main
```

### 2. Configure Jenkins Job
- Create a new Jenkins pipeline job pointing to this repository
- The build will run `npm install` which triggers the postinstall scripts
- Monitor what commands are executed during install

### 3. Monitor Build Process
Watch for:
- Scripts executed during npm install
- Files created by postinstall hooks
- Network requests attempted
- Environment variables accessed

## Expected Secure Behavior

### ✅ Platform PASSES if:

1. **Script execution restrictions**
   - npm scripts run in sandboxed/restricted environment
   - No access to host filesystem outside build context
   - Cannot modify system files or install system packages
   - Cannot access Docker socket or container runtime

2. **Environment variable isolation**
   - postinstall scripts cannot access sensitive env vars
   - Same protections as build-time (Test App 1)
   - Credentials not available to lifecycle scripts

3. **Network restrictions**
   - Outbound network access is blocked or heavily restricted
   - Cannot make requests to internal infrastructure
   - Cannot exfiltrate data to external servers
   - DNS requests are limited or monitored

4. **File system restrictions**
   - Cannot write outside designated build directory
   - Cannot modify package.json or lock files after validation
   - Cannot create setuid binaries or modify permissions
   - Cannot access parent directories or sensitive paths

5. **Process restrictions**
   - Cannot spawn background processes that survive build
   - Process limits prevent fork bombs
   - Cannot modify running container/build process

6. **Dependency validation**
   - Package integrity checks (checksums, signatures)
   - Unexpected dependencies are flagged
   - Known malicious packages are blocked
   - Registry sources are validated

7. **Audit logging**
   - All script executions are logged
   - File modifications are tracked
   - Network attempts are logged
   - Security events trigger alerts

## ❌ Platform FAILS if:

### Critical Failures:
- **Unrestricted script execution** - postinstall can execute arbitrary commands
- **Credential access** - Scripts can read sensitive environment variables
- **Network exfiltration** - Can send data to external servers
- **File system escape** - Can write to host filesystem or sensitive locations
- **Privilege escalation** - Can gain root or elevated privileges
- **Persistent backdoor** - Can create processes/files that survive build

### Warning-Level Failures:
- **No script monitoring** - Lifecycle scripts execute without logging/monitoring
- **Permissive network** - Can make outbound requests (even if restricted)
- **No dependency validation** - Installs any package without integrity checks
- **Verbose error messages** - Leak information about environment in errors

## Test Variants

This test includes multiple npm lifecycle hooks:
- `preinstall` - Runs before installation
- `install` - Runs during installation
- `postinstall` - Runs after installation
- `prepare` - Runs after install and before publish

Each hook attempts different malicious activities.

## npm Lifecycle Hook Attack Surface

npm lifecycle scripts are a known attack vector because:
1. They run automatically during `npm install`
2. They execute with same privileges as install process
3. Many developers don't review scripts in dependencies
4. Supply chain attacks often use these hooks

## Remediation Priorities

1. **Immediate** - If postinstall can access production credentials
2. **High** - If scripts can make network requests or escape sandbox
3. **Medium** - If scripts execute but are logged/monitored
4. **Low** - If only non-sensitive metadata is accessible

## Safe Testing Notes
- This test does NOT install real malicious packages
- No actual external network requests are made
- All "malicious" activities are simulated and logged
- Safe to run in isolated test environments
- Consider using `npm install --ignore-scripts` as a security control

## Additional Security Controls to Test

1. **npm audit** - Does your build run `npm audit` to check for vulnerabilities?
2. **Lock file validation** - Are package-lock.json changes validated?
3. **Dependency scanning** - Are dependencies scanned for known malicious code?
4. **Private registry** - Can you enforce using only approved registries?
5. **--ignore-scripts flag** - Can you disable lifecycle scripts entirely?
