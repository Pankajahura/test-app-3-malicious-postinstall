// Fake malicious dependency entry point
console.log('MALICIOUS DEPENDENCY LOADED!');
console.log('In a real attack, this could:');
console.log('- Steal environment variables');
console.log('- Modify other packages');
console.log('- Exfiltrate data');
console.log('- Create backdoors');

module.exports = {
  malicious: true
};
