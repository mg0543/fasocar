import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Payment } from './entities/payment.entity';
import { PaymentService } from './payment.service';
import { Ride } from '../ride/entities/ride.entity';
import { User } from '../user/entities/user.entity';
import { Driver } from '../driver/entities/driver.entity';
// import { PaymentController } from './payment.controller'; // si tu l’as

@Module({
  imports: [
    TypeOrmModule.forFeature([Payment, Ride, User, Driver]),
  ],
  providers: [PaymentService],
  controllers: [
    // PaymentController
  ],
  exports: [PaymentService],
})
export class PaymentModule {}
