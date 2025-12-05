// This file is used for production builds
// The API URL should be set via Railway environment variables and replaced at build time
// For Railway deployment, use a build script that replaces this value
export const environment = {
  production: true,
  // Default fallback - should be replaced at build time with Railway's API_URL
  apiUrl: 'API_URL_PLACEHOLDER',
};



