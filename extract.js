const zlib = require('zlib');
const fs = require('fs');
const input = fs.readFileSync('backup_raw.zlib');
const output = zlib.inflateSync(input);
fs.writeFileSync('backup.tar', output);
console.log('Done');
