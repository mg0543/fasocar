// src/carpool/carpool.controller.ts

import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { CarpoolService } from './carpool.service';
import { CreateCarpoolDto } from './dto/create-carpool.dto';
import { UpdateCarpoolDto } from './dto/update-carpool.dto';
import { Carpool } from './entities/carpool.entity';

@Controller('carpools')
export class CarpoolController {
  constructor(private readonly carpoolService: CarpoolService) {}

  @Post()
  @HttpCode(HttpStatus.CREATED)
  create(@Body() dto: CreateCarpoolDto): Promise<Carpool> {
    return this.carpoolService.create(dto);
  }

  @Get()
  findAll(): Promise<Carpool[]> {
    return this.carpoolService.findAll();
  }

  @Get('available')
  findAvailable(): Promise<Carpool[]> {
    return this.carpoolService.findAvailable();
  }

  @Get('driver/:driverId')
  findByDriver(
    @Param('driverId') driverId: string,
  ): Promise<Carpool[]> {
    return this.carpoolService.findByDriver(driverId);
  }

  @Get(':id')
  findOne(@Param('id') id: string): Promise<Carpool> {
    return this.carpoolService.findOne(id);
  }

  @Patch(':id')
  update(
    @Param('id') id: string,
    @Body() dto: UpdateCarpoolDto,
  ): Promise<Carpool> {
    return this.carpoolService.update(id, dto);
  }

  @Post(':id/book')
  bookSeat(
    @Param('id') id: string,
    @Query('seats') seats?: string,
  ): Promise<Carpool> {
    const nbSeats = seats ? parseInt(seats, 10) : 1;
    return this.carpoolService.bookSeat(id, nbSeats);
  }

  @Post(':id/cancel-booking')
  cancelBooking(
    @Param('id') id: string,
    @Query('seats') seats?: string,
  ): Promise<Carpool> {
    const nbSeats = seats ? parseInt(seats, 10) : 1;
    return this.carpoolService.cancelBooking(id, nbSeats);
  }

  @Post(':id/start')
  start(@Param('id') id: string): Promise<Carpool> {
    return this.carpoolService.startCarpool(id);
  }

  @Post(':id/complete')
  complete(@Param('id') id: string): Promise<Carpool> {
    return this.carpoolService.completeCarpool(id);
  }

  @Post(':id/cancel')
  cancel(@Param('id') id: string): Promise<Carpool> {
    return this.carpoolService.cancelCarpool(id);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  async remove(@Param('id') id: string): Promise<void> {
    await this.carpoolService.remove(id);
  }
}
