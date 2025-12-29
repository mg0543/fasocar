// src/driver/driver.controller.ts

import {
  Controller,
  Get,
  Post,
  Patch,
  Body,
  Param,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { DriverService } from './driver.service';
import { Driver } from './entities/driver.entity';
import { CreateDriverDto } from './dto/create-driver.dto';
import { UpdateDriverDto } from './dto/update-driver.dto';

@Controller('drivers')
export class DriverController {
  constructor(private readonly driverService: DriverService) {}

  // Création d'un driver (inscription chauffeur)
  @Post()
  @HttpCode(HttpStatus.CREATED)
  create(@Body() dto: CreateDriverDto): Promise<Driver> {
    return this.driverService.create(dto);
  }

  // Liste de tous les drivers (admin)
  @Get()
  findAll(): Promise<Driver[]> {
    return this.driverService.findAll();
  }

  // Liste des drivers disponibles (en ligne)
  @Get('available')
  findAvailable(): Promise<Driver[]> {
    return this.driverService.findAvailable();
  }

  // Détail d'un driver
  @Get(':id')
  findOne(@Param('id') id: string): Promise<Driver> {
    return this.driverService.findOne(id);
  }

  // Mise à jour générique
  @Patch(':id')
  update(
    @Param('id') id: string,
    @Body() dto: UpdateDriverDto,
  ): Promise<Driver> {
    return this.driverService.update(id, dto);
  }

  // Approber un driver (admin)
  @Post(':id/approve')
  approve(@Param('id') id: string): Promise<Driver> {
    return this.driverService.approveDriver(id);
  }

  // Rejeter un driver (admin)
  @Post(':id/reject')
  reject(@Param('id') id: string): Promise<Driver> {
    return this.driverService.rejectDriver(id);
  }

  // Suspendre un driver
  @Post(':id/suspend')
  suspend(@Param('id') id: string): Promise<Driver> {
    return this.driverService.suspendDriver(id);
  }

  // Mettre en ligne / hors ligne
  // Body attendu : { "available": true } ou { "available": false }
  @Post(':id/availability')
  setAvailability(
    @Param('id') id: string,
    @Body('available') available: boolean,
  ): Promise<Driver> {
    return this.driverService.setAvailability(id, available);
  }
}
