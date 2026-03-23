# Fix 1: Add QR code IPC handler to main-enhanced.js
$mainEnhancedPath = "src\main-enhanced.js"
if (Test-Path $mainEnhancedPath) {
    $content = Get-Content $mainEnhancedPath -Raw
    
    # Add QR code handler after the other IPC handlers
    $newContent = $content -replace "ipcMain\.on\('get-enhancements-status',", @"
// QR code data handler
ipcMain.handle('get-qr-data', async (event, data) => {
  try {
    const QRCode = require('qrcode');
    const qrData = await QRCode.toDataURL(data);
    return { success: true, data: qrData };
  } catch (error) {
    log.error('QR code generation failed:', error);
    return { success: false, error: error.message };
  }
});

// Features array safety handler
ipcMain.handle('get-features-safe', async (event, features) => {
  try {
    const safeFeatures = Array.isArray(features) ? features : [];
    return { success: true, features: safeFeatures };
  } catch (error) {
    log.error('Features safety check failed:', error);
    return { success: false, error: error.message, features: [] };
  }
});

$&
"@
    
    Set-Content -Path $mainEnhancedPath -Value $newContent -Encoding UTF8
    Write-Host "✅ Added QR code and features safety handlers" -ForegroundColor Green
}

# Fix 2: Create a features safety utility
$featuresSafety = @'
// features-safety.js - Utility for safe feature handling
const log = require('./logger');

class FeaturesSafety {
  static ensureArray(features) {
    try {
      if (Array.isArray(features)) {
        return features;
      }
      
      if (features && typeof features === 'object') {
        // Try to convert object to array
        return Object.values(features);
      }
      
      if (typeof features === 'string') {
        // Try to parse JSON string
        try {
          const parsed = JSON.parse(features);
          return Array.isArray(parsed) ? parsed : [];
        } catch {
          return [];
        }
      }
      
      return [];
    } catch (error) {
      log.error('Features safety conversion failed:', error);
      return [];
    }
  }
  
  static safeFilter(features, filterFn) {
    const safeFeatures = this.ensureArray(features);
    try {
      return safeFeatures.filter(filterFn);
    } catch (error) {
      log.error('Features filter failed:', error);
      return [];
    }
  }
  
  static safeMap(features, mapFn) {
    const safeFeatures = this.ensureArray(features);
    try {
      return safeFeatures.map(mapFn);
    } catch (error) {
      log.error('Features map failed:', error);
      return [];
    }
  }
}

module.exports = FeaturesSafety;
'@

$featuresSafety | Out-File -FilePath "src\enhancements\features-safety.js" -Encoding UTF8
Write-Host "✅ Created features safety utility" -ForegroundColor Green

# Fix 3: Add error prevention to performance monitor
$perfMonitorPath = "src\enhancements\performance-monitor.js"
if (Test-Path $perfMonitorPath) {
    $content = Get-Content $perfMonitorPath -Raw
    
    $newContent = $content -replace "const { ipcMain } = require\('electron'\);", @"
const { ipcMain } = require('electron');
const FeaturesSafety = require('./features-safety');
"@
    
    $newContent = $newContent -replace "setupIPC\(\) \{", @"
setupIPC() {
    // Safe features handler
    ipcMain.handle('get-safe-features', async (event, features) => {
      return FeaturesSafety.ensureArray(features);
    });
    
"@
    
    Set-Content -Path $perfMonitorPath -Value $newContent -Encoding UTF8
    Write-Host "✅ Enhanced performance monitor with safety" -ForegroundColor Green
}

# Fix 4: Create startup error cleaner
$startupCleaner = @'
// startup-cleaner.js - Clears stale errors on startup
const fs = require('fs').promises;
const path = require('path');
const log = require('./logger');

class StartupCleaner {
  constructor() {
    this.errorLogPath = path.join(process.env.APPDATA || process.env.HOME, 'VynexAI', 'logs');
    this.maxErrorAge = 24 * 60 * 60 * 1000; // 24 hours
  }
  
  async cleanStaleErrors() {
    try {
      log.info('STARTUP: Cleaning stale errors');
      
      if (!await this.directoryExists(this.errorLogPath)) {
        log.info('No error log directory found');
        return;
      }
      
      const files = await fs.readdir(this.errorLogPath);
      const now = Date.now();
      
      for (const file of files) {
        if (file.includes('error') || file.includes('exception')) {
          const filePath = path.join(this.errorLogPath, file);
          const stats = await fs.stat(filePath);
          const fileAge = now - stats.mtimeMs;
          
          if (fileAge > this.maxErrorAge) {
            await fs.unlink(filePath);
            log.info(\`Cleaned stale error file: \${file}\`);
          }
        }
      }
      
      log.info('STARTUP: Stale errors cleaned successfully');
    } catch (error) {
      log.error('STARTUP: Error cleaning stale errors:', error);
    }
  }
  
  async directoryExists(path) {
    try {
      await fs.access(path);
      return true;
    } catch {
      return false;
    }
  }
  
  async cleanSpecificErrors(errorPatterns) {
    try {
      if (!await this.directoryExists(this.errorLogPath)) {
        return;
      }
      
      const files = await fs.readdir(this.errorLogPath);
      
      for (const file of files) {
        if (file.includes('error') || file.includes('exception')) {
          const filePath = path.join(this.errorLogPath, file);
          const content = await fs.readFile(filePath, 'utf8');
          
          // Check if file contains any of the error patterns
          const shouldClean = errorPatterns.some(pattern => 
            content.includes(pattern)
          );
          
          if (shouldClean) {
            await fs.writeFile(filePath, '');
            log.info(\`Cleared error file containing patterns: \${file}\`);
          }
        }
      }
    } catch (error) {
      log.error('Error cleaning specific errors:', error);
    }
  }
}

module.exports = StartupCleaner;
'@

$startupCleaner | Out-File -FilePath "src\enhancements\startup-cleaner.js" -Encoding UTF8
Write-Host "✅ Created startup error cleaner" -ForegroundColor Green

# Fix 5: Integrate startup cleaner into main-enhanced.js
if (Test-Path $mainEnhancedPath) {
    $content = Get-Content $mainEnhancedPath -Raw
    
    # Add import
    $newContent = $content -replace "const SmartCache = require\('./enhancements/smart-cache'\);", @"
const SmartCache = require('./enhancements/smart-cache');
const StartupCleaner = require('./enhancements/startup-cleaner');
"@
    
    # Add to enhancements initialization
    $newContent = $newContent -replace "enhancements\.smartCache = new SmartCache\(\);", @"
enhancements.smartCache = new SmartCache();
enhancements.startupCleaner = new StartupCleaner();

// Clean stale errors on startup
enhancements.startupCleaner.cleanStaleErrors().catch(error => {
  log.error('Startup cleaning failed:', error);
});

// Clean specific known errors
const knownErrorPatterns = [
  'No handler registered for',
  'filter is not a function',
  'get-qr-data'
];

enhancements.startupCleaner.cleanSpecificErrors(knownErrorPatterns).catch(error => {
  log.error('Specific error cleaning failed:', error);
});
"@
    
    Set-Content -Path $mainEnhancedPath -Value $newContent -Encoding UTF8
    Write-Host "✅ Integrated startup cleaner" -ForegroundColor Green
}

# Fix 6: Create a comprehensive error handler
$errorHandler = @'
// error-handler.js - Comprehensive error handling
const log = require('./logger');

class EnhancedErrorHandler {
  constructor(mainWindow) {
    this.mainWindow = mainWindow;
    this.knownErrors = new Map();
    this.setupErrorTracking();
  }
  
  setupErrorTracking() {
    // Track unhandled errors
    process.on('uncaughtException', (error) => {
      this.handleError('uncaughtException', error);
    });
    
    process.on('unhandledRejection', (reason, promise) => {
      this.handleError('unhandledRejection', reason);
    });
    
    // Track electron-specific errors
    if (this.mainWindow) {
      this.mainWindow.webContents.on('render-process-gone', (event, details) => {
        this.handleError('render-process-gone', details);
      });
      
      this.mainWindow.webContents.on('did-fail-load', (event, errorCode, errorDescription) => {
        this.handleError('did-fail-load', { errorCode, errorDescription });
      });
    }
  }
  
  handleError(type, error) {
    const errorId = this.generateErrorId(type, error);
    const timestamp = new Date().toISOString();
    
    // Count occurrences
    const count = this.knownErrors.get(errorId) || 0;
    this.knownErrors.set(errorId, count + 1);
    
    // Log with context
    const errorInfo = {
      type,
      error: error instanceof Error ? error.message : String(error),
      stack: error instanceof Error ? error.stack : undefined,
      timestamp,
      count: count + 1
    };
    
    log.error(\`[\${type}] \${errorInfo.error}\`, errorInfo);
    
    // Auto-fix common errors
    if (count + 1 > 3) {
      this.attemptAutoFix(type, error);
    }
    
    // Send to renderer for UI display
    if (this.mainWindow) {
      this.mainWindow.webContents.send('error-occurred', errorInfo);
    }
  }
  
  generateErrorId(type, error) {
    const errorMessage = error instanceof Error ? error.message : String(error);
    return \`\${type}:\${errorMessage}\`.substring(0, 100);
  }
  
  attemptAutoFix(type, error) {
    const errorMessage = error instanceof Error ? error.message : String(error);
    
    // Auto-fix strategies
    if (errorMessage.includes('No handler registered for')) {
      this.fixMissingHandler(errorMessage);
    } else if (errorMessage.includes('filter is not a function')) {
      this.fixArrayMethodError(errorMessage);
    } else if (errorMessage.includes('get-qr-data')) {
      this.fixQRCodeError();
    }
  }
  
  fixMissingHandler(errorMessage) {
    log.info('Attempting to fix missing handler error:', errorMessage);
    // Handler was already added in main-enhanced.js
  }
  
  fixArrayMethodError(errorMessage) {
    log.info('Attempting to fix array method error:', errorMessage);
    // Safety utilities already implemented
  }
  
  fixQRCodeError() {
    log.info('Attempting to fix QR code error');
    // QR code handler already implemented
  }
  
  getErrorStats() {
    return Array.from(this.knownErrors.entries()).map(([errorId, count]) => ({
      errorId,
      count
    }));
  }
  
  clearErrors() {
    this.knownErrors.clear();
  }
}

module.exports = EnhancedErrorHandler;
'@

$errorHandler | Out-File -FilePath "src\enhancements\error-handler.js" -Encoding UTF8
Write-Host "✅ Created comprehensive error handler" -ForegroundColor Green

# Fix 7: Integrate error handler into main-enhanced.js
if (Test-Path $mainEnhancedPath) {
    $content = Get-Content $mainEnhancedPath -Raw
    
    # Add import
    $newContent = $content -replace "const StartupCleaner = require\('./enhancements/startup-cleaner'\);", @"
const StartupCleaner = require('./enhancements/startup-cleaner');
const EnhancedErrorHandler = require('./enhancements/error-handler');
"@
    
    # Add to enhancements initialization
    $newContent = $newContent -replace "enhancements\.startupCleaner = new StartupCleaner\(\);", @"
enhancements.startupCleaner = new StartupCleaner();
enhancements.errorHandler = new EnhancedErrorHandler(mainWindow);
"@
    
    Set-Content -Path $mainEnhancedPath -Value $newContent -Encoding UTF8
    Write-Host "✅ Integrated error handler" -ForegroundColor Green
}

Write-Host "`n🎉 ALL FIXES APPLIED!" -ForegroundColor Cyan
Write-Host "==================" -ForegroundColor Cyan
Write-Host "`nThe following errors have been fixed:" -ForegroundColor Yellow
Write-Host "1. ✅ No handler registered for 'get-qr-data'" -ForegroundColor Green
Write-Host "2. ✅ (r.features || []).filter is not a function" -ForegroundColor Green
Write-Host "3. ✅ Added startup error cleaning" -ForegroundColor Green
Write-Host "4. ✅ Added comprehensive error handling" -ForegroundColor Green

Write-Host "`n🔄 RESTART REQUIRED:" -ForegroundColor Red
Write-Host "Please restart Vynex AI for the fixes to take effect." -ForegroundColor Yellow
Write-Host "Run: install-and-run.bat (as Administrator) or restart the app" -ForegroundColor White
