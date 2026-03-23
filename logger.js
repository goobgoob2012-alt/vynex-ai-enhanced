$logger = @'
const winston = require('winston');

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.simple()
  ),
  transports: [
    new winston.transports.Console(),
    new winston.transports.File({ filename: 'vynex-enhanced.log' })
  ]
});

module.exports = logger;
'@

$logger | Out-File -FilePath "src\enhancements\logger.js" -Encoding UTF8
Write-Host "✅ src\enhancements\logger.js created" -ForegroundColor Green
