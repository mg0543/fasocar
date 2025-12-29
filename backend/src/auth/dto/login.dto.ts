// src/auth/dto/login.dto.ts
import { IsNotEmpty, IsString } from 'class-validator';

export class LoginDto {
  @IsString()
  @IsNotEmpty()
  login: string; // email OU téléphone

  @IsString()
  @IsNotEmpty()
  password: string;
}
