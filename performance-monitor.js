$perfMonitor = @'
const { ipcMain } = require('electron');
const log = require('./logger');

class PerformanceMonitor {
  constructor(mainWindow) {
    this.mainWindow = mainWindow;
    this.setupIPC();
    log.info('Performance Monitor initialized');
  }
  
  setupIPC() {
    ipcMain.on('get-performance-metrics', (event) => {
      event.reply('performance-metrics-response', {
        cpu: 25,
        memory: 45,
        disk: 60
      });
    });
  }
}

module.exports = PerformanceMonitor;
'@

$perfMonitor | Out-File -FilePath "src\enhancements\performance-monitor.js" -Encoding UTF8
Write-Host "✅ src\enhancements\performance-monitor.js created" -ForegroundColor Green
