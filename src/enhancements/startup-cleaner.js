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
