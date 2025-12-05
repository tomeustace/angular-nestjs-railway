import { Controller, Get, Header } from '@nestjs/common';
import { AppService } from './app.service';

@Controller()
export class AppController {
  constructor(private readonly appService: AppService) {}

  @Get()
  @Header('Content-Type', 'application/json')
  getData() {
    return { message: 'API is running', version: '1.0.0' };
  }

  @Get('health')
  @Header('Content-Type', 'application/json')
  health() {
    return { status: 'ok', timestamp: new Date().toISOString() };
  }
}



