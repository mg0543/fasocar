// src/ride/dto/update-ride.dto.ts
import { PartialType } from '@nestjs/mapped-types';
import { IsEnum, IsOptional, IsNumber, Min, Max, IsString } from 'class-validator';
import { CreateRideDto } from './create-ride.dto';
import { RideStatus } from '../entities/ride.entity';

export class UpdateRideDto extends PartialType(CreateRideDto) {
  @IsOptional()
  @IsEnum(RideStatus)
  status?: RideStatus;

  @IsOptional()
  @IsNumber()
  @Min(0)
  finalPrice?: number;

  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(5)
  rating?: number;

  @IsOptional()
  @IsString()
  comment?: string;
}