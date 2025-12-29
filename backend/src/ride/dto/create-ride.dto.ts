// src/ride/dto/create-ride.dto.ts

import {
  IsOptional,
  IsString,
  IsNumber,
  Min,
  IsEnum,
} from 'class-validator';
import { ServiceType } from '../../common/pricing.util';

export class CreateRideDto {
  // On ne met plus passengerId ici : on le prend depuis le token (JWT)

  @IsOptional()
  @IsString()
  passengerPhone?: string;

  @IsString()
  pickupLocation: string;

  @IsString()
  dropoffLocation: string;

  @IsOptional()
  @IsNumber()
  pickupLatitude?: number;

  @IsOptional()
  @IsNumber()
  pickupLongitude?: number;

  @IsOptional()
  @IsNumber()
  dropoffLatitude?: number;

  @IsOptional()
  @IsNumber()
  dropoffLongitude?: number;

  // Type de service : moto / car_eco / car_confort / car_luxe
  @IsOptional()
  @IsEnum(ServiceType)
  serviceType?: ServiceType;

  // Distance estimée en km (pour le calcul du prix dynamique)
  @IsOptional()
  @IsNumber()
  @Min(0)
  distanceKm?: number;

  // Si le front envoie déjà un prix, on le prend, sinon on calcule côté backend
  @IsOptional()
  @IsNumber()
  @Min(0)
  estimatedPrice?: number;
}
