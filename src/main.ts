import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule, readAppEnvironment } from './modules/app.module';

async function bootstrap(): Promise<void> {
  const configuration = readAppEnvironment();
  const app = await NestFactory.create(AppModule, { logger: ['error', 'warn', 'log'] });
  await app.listen(configuration.port);
}

void bootstrap();
