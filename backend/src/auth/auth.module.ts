// src/auth/auth.module.ts
import { Module, forwardRef } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { PassportModule } from '@nestjs/passport';

import { AuthService } from './auth.service';
import { AuthController } from './auth.controller';
import { JwtStrategy } from './jwt.strategy';
import { JwtAuthGuard } from './jwt-auth.guard';
import { UserModule } from '../user/user.module';

@Module({
  imports: [
    // Auth par JWT
    PassportModule.register({ defaultStrategy: 'jwt' }),

    // Pour pouvoir injecter UserService dans AuthService
    forwardRef(() => UserModule),

    // Config simple du JWT (sans ConfigService, sans useFactory)
    JwtModule.register({
      secret: 'CHANGE_ME_IN_PROD', // tu pourras mettre process.env.JWT_SECRET plus tard
      signOptions: { expiresIn: '7d' }, // token valable 7 jours
    }),
  ],
  controllers: [AuthController],
  providers: [AuthService, JwtStrategy, JwtAuthGuard],
  exports: [AuthService, JwtModule, JwtAuthGuard],
})
export class AuthModule {}
