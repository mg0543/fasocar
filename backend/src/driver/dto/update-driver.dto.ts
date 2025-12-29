import {
  IsString,
  IsEmail,
  MinLength,
  IsOptional,
  IsInt,
  Min,
  IsBoolean,
  IsEnum,
  MaxLength,
} from 'class-validator';
import { DriverStatus } from '../entities/driver.entity';

export class UpdateDriverDto {
  @IsOptional()
  @IsString()
  @MaxLength(100)
  firstName?: string;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  lastName?: string;

  @IsOptional()
  @IsEmail()
  @MaxLength(200)
  email?: string;

  @IsOptional()
  @IsString()
  @MaxLength(50)
  phone?: string;

  @IsOptional()
  @IsString()
  @MinLength(6)
  password?: string;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  licenseNumber?: string;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  vehicleModel?: string;

  @IsOptional()
  @IsString()
  @MaxLength(50)
  vehiclePlate?: string;

  @IsOptional()
  @IsString()
  @MaxLength(50)
  vehicleColor?: string;

  @IsOptional()
  @IsInt()
  @Min(1)
  vehicleCapacity?: number;

  @IsOptional()
  @IsEnum(DriverStatus)
  status?: DriverStatus;

  @IsOptional()
  @IsBoolean()
  isAvailable?: boolean;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
