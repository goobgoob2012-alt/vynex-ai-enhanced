$smartCache = @'
const { ipcMain } = require('electron');
const log = require('./logger');

class SmartCache {
  constructor() {
    this.cache = new Map();
    this.setupIPC();
    log.info('Smart Cache initialized');
  }
  
  setupIPC() {
    ipcMain.on('cache-conversation', (event, conversationId, messages) => {
      this.cache.set(conversationId, messages);
      log.info(\`Cached conversation: \${conversationId}\`);
    });
  }
}

module.exports = SmartCache;
'@

$smartCache | Out-File -FilePath "src\enhancements\smart-cache.js" -Encoding UTF8
Write-Host "✅ src\enhancements\smart-cache.js created" -ForegroundColor Green
