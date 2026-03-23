$mainEnhanced = @'
const { app, BrowserWindow, ipcMain, dialog, Menu, Tray, nativeImage } = require('electron');
const path = require('path');
const log = require('./enhancements/logger');

// Import enhancements
const EnhancedAutoUpdater = require('./enhancements/auto-updater');
const PerformanceMonitor = require('./enhancements/performance-monitor');
const SmartCache = require('./enhancements/smart-cache');

let mainWindow = null;
let tray = null;
let enhancements = {};

function createWindow() {
  log.info('Creating main window...');
  
  mainWindow = new BrowserWindow({
    width: 1200,
    height: 800,
    minWidth: 800,
    minHeight: 600,
    icon: path.join(__dirname, '../assets/icon.ico'),
    webPreferences: {
      nodeIntegration: true,
      contextIsolation: false,
      enableRemoteModule: true
    },
    show: false
  });

  mainWindow.loadFile('src/index.html');

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
    mainWindow.maximize();
    
    // Initialize enhancements
    initializeEnhancements();
  });

  // Create tray icon
  createTray();
}

function initializeEnhancements() {
  log.info('Initializing enhancements...');
  
  try {
    enhancements.autoUpdater = new EnhancedAutoUpdater(mainWindow);
    enhancements.performanceMonitor = new PerformanceMonitor(mainWindow);
    enhancements.smartCache = new SmartCache();
    
    log.info('All enhancements initialized');
    
    // Check for updates after 5 seconds
    setTimeout(() => {
      enhancements.autoUpdater.checkForUpdates();
    }, 5000);
    
  } catch (error) {
    log.error('Failed to initialize enhancements:', error);
  }
}

function createTray() {
  try {
    const iconPath = path.join(__dirname, '../assets/icon.ico');
    const icon = nativeImage.createFromPath(iconPath);
    
    tray = new Tray(icon.resize({ width: 16, height: 16 }));
    
    const contextMenu = Menu.buildFromTemplate([
      {
        label: 'Show Vynex AI',
        click: () => {
          if (mainWindow) {
            mainWindow.show();
            mainWindow.focus();
          }
        }
      },
      {
        label: 'Check for Updates',
        click: () => {
          if (enhancements.autoUpdater) {
            enhancements.autoUpdater.checkForUpdates();
          }
        }
      },
      { type: 'separator' },
      {
        label: 'Quit',
        click: () => {
          app.isQuitting = true;
          app.quit();
        }
      }
    ]);
    
    tray.setToolTip('Vynex AI Enhanced');
    tray.setContextMenu(contextMenu);
    
  } catch (error) {
    log.error('Failed to create tray icon:', error);
  }
}

app.whenReady().then(() => {
  createWindow();
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    app.quit();
  }
});

module.exports = { mainWindow, enhancements };
'@

$mainEnhanced | Out-File -FilePath "src\main-enhanced.js" -Encoding UTF8
Write-Host "✅ src\main-enhanced.js created" -ForegroundColor Green
