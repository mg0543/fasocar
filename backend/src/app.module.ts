// src/app.module.ts
import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigModule } from '@nestjs/config';

import { UserModule } from './user/user.module';
import { DriverModule } from './driver/driver.module';
import { RideModule } from './ride/ride.module';
import { CarpoolModule } from './carpool/carpool.module';
import { PaymentModule } from './payment/payment.module';
import { AuthModule } from './auth/auth.module';

@Module({
  imports: [
    // Charge les variables d'environnement si tu en ajoutes plus tard (.env)
    ConfigModule.forRoot({
      isGlobal: true,
    }),

    // Connexion PostgreSQL
    TypeOrmModule.forRoot({
      type: 'postgres',
      host: 'localhost',
      port: 5432,
      username: 'postgres',     // 👈 utilisateur
      password: 'password',     // 👈 mot de passe (le même que dans psql)
      database: 'fasocar',
      autoLoadEntities: true,
      synchronize: true,
      // logging: true,
    }),

    // Modules métier
    UserModule,
    DriverModule,
    RideModule,
    CarpoolModule,
    PaymentModule,
    AuthModule,
  ],
  controllers: [],
  providers: [], // 👈 PLUS AUCUN APP_GUARD ICI
})
export class AppModule {}
