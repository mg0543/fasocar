// src/main.ts
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // 🔥 Autoriser les appels depuis ton front (Flutter Web, localhost)
  app.enableCors({
    origin: true,         // accepte toutes les origins en dev
    credentials: true,    // si un jour tu utilises des cookies
  });

  await app.listen(3000);
  console.log('🚕 FasoCar API running on http://localhost:3000');
}
bootstrap();
