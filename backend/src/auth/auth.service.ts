// src/auth/auth.service.ts
import {
  Injectable,
  UnauthorizedException,
  BadRequestException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';

import { UserService } from '../user/user.service';
import { LoginDto } from './dto/login.dto';
import { JwtPayload } from './jwt-payload.interface';
import { User } from '../user/entities/user.entity';

@Injectable()
export class AuthService {
  constructor(
    private readonly userService: UserService,
    private readonly jwtService: JwtService,
  ) {}

  /**
   * Valide l'utilisateur à partir d'un login (email ou téléphone) + mot de passe.
   */
  async validateUser(login: string, password: string): Promise<User> {
    const user = await this.userService.findByEmailOrPhone(login);

    if (!user) {
      throw new UnauthorizedException('Identifiants invalides');
    }

    const passwordOk = await bcrypt.compare(password, user.password);
    if (!passwordOk) {
      throw new UnauthorizedException('Identifiants invalides');
    }

    if (!user.isActive) {
      throw new BadRequestException(
        "Ce compte est désactivé. Contactez le support.",
      );
    }

    return user;
  }

  /**
   * Génère un JWT pour l'utilisateur validé.
   */
  async login(dto: LoginDto) {
    const user = await this.validateUser(dto.login, dto.password);

    const payload: JwtPayload = {
      sub: user.id,
      email: user.email,
      phone: user.phone,
      role: user.role,
    };

    const accessToken = await this.jwtService.signAsync(payload);

    // On ne renvoie pas le mot de passe
    const { password, ...safeUser } = user;

    return {
      accessToken,
      tokenType: 'Bearer',
      user: safeUser,
    };
  }

  /**
   * Récupère le profil complet en base à partir de l'id utilisateur.
   */
  async getProfile(userId: string) {
    return this.userService.findOne(userId);
  }
}
