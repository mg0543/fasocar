// src/carpool/carpool.module.ts

import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Carpool } from './entities/carpool.entity';
import { CarpoolService } from './carpool.service';
import { CarpoolController } from './carpool.controller';

@Module({
  imports: [
    TypeOrmModule.forFeature([Carpool]), // <-- C'EST ÇA QUI DONNE CarpoolRepository
  ],
  controllers: [CarpoolController],
  providers: [CarpoolService],
  exports: [CarpoolService],
})
export class CarpoolModule {}
