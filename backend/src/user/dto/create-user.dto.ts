// src/user/dto/create-user.dto.ts
import {
  IsEmail,
  IsNotEmpty,
  IsOptional,
  MinLength,
  IsEnum,
} from 'class-validator';
import { UserRole } from '../entities/user.entity';

export class CreateUserDto {
  @IsNotEmpty()
  firstName: string;

  @IsNotEmpty()
  lastName: string;

  @IsEmail()
  email: string;

  @IsNotEmpty()
  phone: string; // On pourra spécialiser plus tard (format BF, etc.)

  @IsNotEmpty()
  @MinLength(6)
  password: string;

  // Optionnel : par défaut ce sera 'passenger'
  @IsOptional()
  @IsEnum(UserRole)
  role?: UserRole;
}
