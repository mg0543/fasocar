// src/ride/ride.controller.ts

import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  HttpCode,
  HttpStatus,
  UseGuards,
} from '@nestjs/common';
import { RideService } from './ride.service';
import { CreateRideDto } from './dto/create-ride.dto';
import { UpdateRideDto } from './dto/update-ride.dto';
import { Ride } from './entities/ride.entity';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';

@Controller('rides')
export class RideController {
  constructor(private readonly rideService: RideService) {}

  // Créer une nouvelle course (PASSAGER connecté)
  @Post()
  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  create(
    @Body() dto: CreateRideDto,
    @CurrentUser() user: any,
  ): Promise<Ride> {
    // l'id du passager vient du token JWT
    return this.rideService.createForPassenger(user.sub, dto);
  }

  // Toutes les courses (pour debug / admin)
  @Get()
  findAll(): Promise<Ride[]> {
    return this.rideService.findAll();
  }

  // Courses du passager connecté
  @Get('me')
  @UseGuards(JwtAuthGuard)
  findMyRides(@CurrentUser() user: any): Promise<Ride[]> {
    return this.rideService.findByPassenger(user.sub);
  }

  // Courses d'un passager par ID (utile dashboard admin)
  @Get('passenger/:passengerId')
  findByPassenger(
    @Param('passengerId') passengerId: string,
  ): Promise<Ride[]> {
    return this.rideService.findByPassenger(passengerId);
  }

  // Courses d'un driver
  @Get('driver/:driverId')
  findByDriver(
    @Param('driverId') driverId: string,
  ): Promise<Ride[]> {
    return this.rideService.findByDriver(driverId);
  }

  // Une course par ID
  @Get(':id')
  findOne(@Param('id') id: string): Promise<Ride> {
    return this.rideService.findOne(id);
  }

  // Mise à jour générique (plutôt pour admin)
  @Patch(':id')
  update(
    @Param('id') id: string,
    @Body() dto: UpdateRideDto,
  ): Promise<Ride> {
    return this.rideService.update(id, dto);
  }

  // Un driver accepte la course
  // Body attendu : { "driverId": "...", "driverPhone": "..." }
  @Post(':id/accept')
  acceptRide(
    @Param('id') id: string,
    @Body('driverId') driverId: string,
    @Body('driverPhone') driverPhone: string,
  ): Promise<Ride> {
    return this.rideService.acceptRide(id, driverId, driverPhone);
  }

  // Démarrer la course
  @Post(':id/start')
  startRide(@Param('id') id: string): Promise<Ride> {
    return this.rideService.startRide(id);
  }

  // Terminer la course
  // Body optionnel : { "finalPrice": 2500 }
  @Post(':id/complete')
  completeRide(
    @Param('id') id: string,
    @Body('finalPrice') finalPrice?: number,
  ): Promise<Ride> {
    return this.rideService.completeRide(id, finalPrice);
  }

  // Annuler la course
  @Post(':id/cancel')
  cancelRide(@Param('id') id: string): Promise<Ride> {
    return this.rideService.cancelRide(id);
  }

  // Noter la course
  // Body : { "rating": 5, "comment": "..." }
  @Post(':id/rate')
  rateRide(
    @Param('id') id: string,
    @Body('rating') rating: number,
    @Body('comment') comment?: string,
  ): Promise<Ride> {
    return this.rideService.rateRide(id, rating, comment);
  }

  // Supprimer une course
  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  async remove(@Param('id') id: string): Promise<void> {
    await this.rideService.remove(id);
  }
}
