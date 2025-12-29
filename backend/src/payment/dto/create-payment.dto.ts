import { IsUUID, IsOptional, IsNumber, IsString } from 'class-validator';

export class CreatePaymentDto {
  @IsUUID()
  rideId: string;

  @IsOptional()
  @IsUUID()
  userId?: string;

  @IsOptional()
  @IsUUID()
  driverId?: string;

  @IsNumber()
  amount: number;

  // On garde "method" comme nom unique (pas provider)
  @IsString()
  method: string;

  @IsOptional()
  @IsString()
  currency?: string;

  @IsOptional()
  @IsString()
  notes?: string;
}
