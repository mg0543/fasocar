// src/user/dto/update-user.dto.ts
import { IsBoolean, IsOptional, IsEmail, IsString, MinLength, Matches } from 'class-validator';

export class UpdateUserDto {
  @IsOptional()
  @IsString()
  firstName?: string;

  @IsOptional()
  @IsString()
  lastName?: string;

  @IsOptional()
  @IsEmail()
  email?: string;

  @IsOptional()
  @Matches(/^(\+226)?[0-9]{8}$/, {
    message: 'Le numéro de téléphone doit être valide (format burkinabé)',
  })
  phone?: string;

  @IsOptional()
  @MinLength(8, { message: 'Le mot de passe doit contenir au moins 8 caractères' })
  password?: string;

  @IsOptional()
  @IsString()
  profilePicture?: string;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}