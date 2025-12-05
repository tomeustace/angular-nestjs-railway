/**
 * This is not a production server yet!
 * This is only a minimal backend to get started.
 */

import 'dotenv/config';
import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app/app.module';
import { HttpExceptionFilter } from './app/http-exception.filter';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Enable CORS for Angular client
  // Allow localhost for development and Railway frontend URL for production
  const corsOrigins = ['http://localhost:4200', 'http://localhost:4201'];

  // Add production frontend URL from environment variable if set
  // Supports comma-separated values for multiple origins
  if (process.env.CORS_ORIGIN) {
    const origins = process.env.CORS_ORIGIN.split(',').map((origin) =>
      origin.trim()
    );
    corsOrigins.push(...origins);
  }

  // If RAILWAY_PUBLIC_DOMAIN is set (Railway provides this), add it to allowed origins
  if (process.env.RAILWAY_PUBLIC_DOMAIN) {
    const railwayOrigin = `https://${process.env.RAILWAY_PUBLIC_DOMAIN}`;
    if (!corsOrigins.includes(railwayOrigin)) {
      corsOrigins.push(railwayOrigin);
    }
  }

  // Determine CORS origin strategy
  // If CORS_ORIGIN is set or NODE_ENV is production, use specific origins
  // Otherwise, allow all origins (development mode)
  const isProduction =
    process.env.NODE_ENV === 'production' || process.env.CORS_ORIGIN;
  const allowedOrigins = isProduction ? corsOrigins : true;

  // Enable CORS with comprehensive configuration
  app.enableCors({
    origin: allowedOrigins,
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'Accept'],
    exposedHeaders: ['Content-Type', 'Authorization'],
  });

  // Ensure all responses (including errors) are JSON
  app.useGlobalFilters(new HttpExceptionFilter());

  const globalPrefix = 'api';
  app.setGlobalPrefix(globalPrefix);
  const port = process.env.PORT || 3000;
  await app.listen(port);
  Logger.log(
    `🚀 Application is running on: http://localhost:${port}/${globalPrefix}`
  );
  Logger.log(
    `Health check available at: http://localhost:${port}/${globalPrefix}/health`
  );
  Logger.log(`NODE_ENV: ${process.env.NODE_ENV || 'not set'}`);
  Logger.log(`CORS_ORIGIN: ${process.env.CORS_ORIGIN || 'not set'}`);
  Logger.log(
    `CORS enabled for origins: ${
      isProduction ? corsOrigins.join(', ') : 'all origins (development)'
    }`
  );
}
bootstrap();



