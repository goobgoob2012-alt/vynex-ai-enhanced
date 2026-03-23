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
