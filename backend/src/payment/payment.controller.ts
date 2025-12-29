import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { PaymentService } from './payment.service';
import { CreatePaymentDto } from './dto/create-payment.dto';
import { UpdatePaymentDto } from './dto/update-payment.dto';

@Controller('payments')
export class PaymentController {
  constructor(private readonly paymentService: PaymentService) {}

  @Post()
  @HttpCode(HttpStatus.CREATED)
  create(@Body() createPaymentDto: CreatePaymentDto) {
    return this.paymentService.create(createPaymentDto);
  }

  @Get()
  findAll() {
    return this.paymentService.findAll();
  }

  @Get('user/:userId')
  findByUser(@Param('userId') userId: string) {
    return this.paymentService.findByUser(userId);
  }

  @Get('driver/:driverId')
  findByDriver(@Param('driverId') driverId: string) {
    return this.paymentService.findByDriver(driverId);
  }

  @Get('ride/:rideId')
  findByRide(@Param('rideId') rideId: string) {
    return this.paymentService.findByRide(rideId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.paymentService.findOne(id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updatePaymentDto: UpdatePaymentDto) {
    return this.paymentService.update(id, updatePaymentDto);
  }

  @Post(':id/complete')
  completePayment(
    @Param('id') id: string,
    @Body('transactionId') transactionId?: string,
  ) {
    return this.paymentService.completePayment(id, transactionId);
  }

  @Post(':id/fail')
  failPayment(@Param('id') id: string, @Body('reason') reason?: string) {
    return this.paymentService.failPayment(id, reason);
  }

  @Post(':id/refund')
  refundPayment(@Param('id') id: string) {
    return this.paymentService.refundPayment(id);
  }

  // ======== MOCK ROUTES (DEV) ========
  @Post(':id/mock-complete')
  mockComplete(@Param('id') id: string) {
    return this.paymentService.mockComplete(id);
  }

  @Post(':id/mock-fail')
  mockFail(@Param('id') id: string, @Body('reason') reason?: string) {
    return this.paymentService.mockFail(id, reason);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(@Param('id') id: string) {
    return this.paymentService.remove(id);
  }
}
