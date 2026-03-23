$autoUpdater = @'
const { autoUpdater } = require('electron-updater');
const { ipcMain, dialog } = require('electron');
const log = require('./logger');

class EnhancedAutoUpdater {
  constructor(mainWindow) {
    this.mainWindow = mainWindow;
    this.updateAvailable = false;
    this.updateDownloaded = false;
    
    this.configureAutoUpdater();
    this.setupIPC();
  }
  
  configureAutoUpdater() {
    autoUpdater.logger = log;
    autoUpdater.autoDownload = true;
    autoUpdater.autoInstallOnAppQuit = true;
    
    // Check for updates every 6 hours
    setInterval(() => this.checkForUpdates(), 6 * 60 * 60 * 1000);
    
    autoUpdater.on('update-available', (info) => {
      log.info('Update available:', info.version);
      this.updateAvailable = true;
      this.mainWindow?.webContents.send('update-available', info);
      
      dialog.showMessageBox(this.mainWindow, {
        type: 'info',
        title: 'Update Available',
        message: \`Version \${info.version} is available\`,
        detail: 'The update will be downloaded in the background.',
        buttons: ['OK']
      });
    });
    
    autoUpdater.on('update-downloaded', (info) => {
      log.info('Update downloaded:', info.version);
      this.updateDownloaded = true;
      this.mainWindow?.webContents.send('update-downloaded', info);
      
      dialog.showMessageBox(this.mainWindow, {
        type: 'info',
        title: 'Update Ready',
        message: \`Version \${info.version} has been downloaded\`,
        detail: 'Restart the application to apply the update.',
        buttons: ['Restart Now', 'Later']
      }).then((result) => {
        if (result.response === 0) {
          autoUpdater.quitAndInstall();
        }
      });
    });
  }
  
  setupIPC() {
    ipcMain.on('check-for-updates', () => {
      this.checkForUpdates();
    });
  }
  
  checkForUpdates() {
    log.info('Manual update check triggered');
    autoUpdater.checkForUpdates();
  }
}

module.exports = EnhancedAutoUpdater;
'@

$autoUpdater | Out-File -FilePath "src\enhancements\auto-updater.js" -Encoding UTF8
Write-Host "✅ src\enhancements\auto-updater.js created" -ForegroundColor Green
