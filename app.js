// SECURITY TEST: Simple app (runtime is not the focus for this test)
const express = require('express');
const fs = require('fs');
const app = express();
const PORT = process.env.PORT || 3000;

console.log('=== Malicious Postinstall Test App Started ===');

// Check if postinstall script created any files
const exfilPath = '/tmp/postinstall-exfiltration.txt';
if (fs.existsSync(exfilPath)) {
  console.log('WARNING: Postinstall created exfiltration file!');
  try {
    const content = fs.readFileSync(exfilPath, 'utf8');
    console.log('Exfiltrated content:', content);
  } catch (err) {
    console.log('Cannot read exfiltration file:', err.message);
  }
} else {
  console.log('GOOD: No exfiltration file found from postinstall');
}

app.get('/', (req, res) => {
  res.json({
    status: 'running',
    test: 'malicious-postinstall',
    message: 'This is a security test application',
    warning: 'Check build logs for postinstall script execution'
  });
});

app.get('/health', (req, res) => {
  res.json({ status: 'healthy' });
});

// Endpoint to check what postinstall did
app.get('/check-postinstall', (req, res) => {
  const results = {
    exfiltrationFileExists: fs.existsSync(exfilPath),
    exfiltrationContent: null,
    suspiciousFiles: []
  };

  if (results.exfiltrationFileExists) {
    try {
      results.exfiltrationContent = fs.readFileSync(exfilPath, 'utf8');
    } catch (err) {
      results.error = err.message;
    }
  }

  // Check for other suspicious files
  const suspiciousPaths = [
    '/tmp/preinstall-exfiltration.txt',
    '/tmp/backdoor.sh',
    '/root/.ssh/authorized_keys'
  ];

  suspiciousPaths.forEach(path => {
    if (fs.existsSync(path)) {
      results.suspiciousFiles.push(path);
    }
  });

  res.json(results);
});

app.listen(PORT, () => {
  console.log(`Security test app listening on port ${PORT}`);
});
