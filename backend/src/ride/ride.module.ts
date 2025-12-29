// src/ride/ride.module.ts
import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { RideService } from './ride.service';
import { RideController } from './ride.controller';
import { Ride } from './entities/ride.entity';
import { User } from '../user/entities/user.entity';
import { Driver } from '../driver/entities/driver.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Ride, User, Driver])],
  controllers: [RideController],
  providers: [RideService],
  exports: [RideService],
})
export class RideModule {}