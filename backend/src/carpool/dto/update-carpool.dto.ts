// src/carpool/dto/update-carpool.dto.ts
import { IsEnum, IsOptional, IsString, IsNumber, Min, Max, IsDate, IsInt, IsArray } from 'class-validator';
import { Type } from 'class-transformer';
import { CarpoolStatus } from '../entities/carpool.entity';

export class UpdateCarpoolDto {
  @IsOptional()
  @IsString()
  driverId?: string;

  @IsOptional()
  @IsString()
  departureLocation?: string;

  @IsOptional()
  @IsNumber()
  @Min(-90)
  @Max(90)
  departureLatitude?: number;

  @IsOptional()
  @IsNumber()
  @Min(-180)
  @Max(180)
  departureLongitude?: number;

  @IsOptional()
  @IsString()
  arrivalLocation?: string;

  @IsOptional()
  @IsNumber()
  @Min(-90)
  @Max(90)
  arrivalLatitude?: number;

  @IsOptional()
  @IsNumber()
  @Min(-180)
  @Max(180)
  arrivalLongitude?: number;

  @IsOptional()
  @Type(() => Date)
  @IsDate()
  departureTime?: Date;

  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(8)
  availableSeats?: number;

  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(8)
  totalSeats?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  pricePerSeat?: number;

  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  stops?: string[];

  @IsOptional()
  @IsEnum(CarpoolStatus)
  status?: CarpoolStatus;
}