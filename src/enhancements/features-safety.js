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
