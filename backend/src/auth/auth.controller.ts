// src/auth/auth.controller.ts
import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { AuthService } from './auth.service';
import { LoginDto } from './dto/login.dto';
import { JwtAuthGuard } from './jwt-auth.guard';
import { CurrentUser } from './current-user.decorator';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  /**
   * Login classique : email/phone + password
   */
  @Post('login')
  async login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  /**
   * Renvoie juste le payload du token (rapide pour debug).
   */
  @UseGuards(JwtAuthGuard)
  @Get('me')
  async me(@CurrentUser() user: any) {
    // user = payload JWT (sub, email, phone, role, iat, exp)
    return user;
  }

  /**
   * Renvoie le profil complet depuis la base (id, nom, rôle, etc.).
   */
  @UseGuards(JwtAuthGuard)
  @Get('profile')
  async profile(@CurrentUser() user: any) {
    // on utilise user.sub = id utilisateur dans le token
    return this.authService.getProfile(user.sub);
  }
}
