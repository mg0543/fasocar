import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import {
  Repository,
  Connection, // TypeORM 0.2.x
  EntityManager,
  FindOneOptions,
  In,
} from 'typeorm';

import { Payment, PaymentStatus } from './entities/payment.entity';
import { CreatePaymentDto } from './dto/create-payment.dto';
import { UpdatePaymentDto } from './dto/update-payment.dto';
import { Ride, RideStatus } from '../ride/entities/ride.entity';
import { User } from '../user/entities/user.entity';
import { Driver } from '../driver/entities/driver.entity';

@Injectable()
export class PaymentService {
  constructor(
    @InjectRepository(Payment)
    private readonly paymentRepo: Repository<Payment>,

    @InjectRepository(Ride)
    private readonly rideRepo: Repository<Ride>,

    @InjectRepository(User)
    private readonly userRepo: Repository<User>,

    @InjectRepository(Driver)
    private readonly driverRepo: Repository<Driver>,

    private readonly connection: Connection,
  ) {}

  // ======== MONEY HELPERS (simple et stable) ========
  private normalizeMoney(value: any): number {
    if (value === null || value === undefined) return 0;
    const n = Number(String(value).replace(',', '.'));
    return Number.isNaN(n) ? 0 : n;
  }

  private toMoneyString(value: number): string {
    return value.toFixed(2);
  }

  private addMoney(a: any, b: any): string {
    return this.toMoneyString(this.normalizeMoney(a) + this.normalizeMoney(b));
  }

  private subMoney(a: any, b: any): string {
    return this.toMoneyString(this.normalizeMoney(a) - this.normalizeMoney(b));
  }

  // walletBalance peut être string OU number selon tes entités
  private setWalletBalance(target: any, newBalanceStr: string) {
    if (typeof target.walletBalance === 'number') {
      target.walletBalance = Number(newBalanceStr);
    } else {
      target.walletBalance = newBalanceStr;
    }
  }

  // ======== CREATE ========
  async create(dto: CreatePaymentDto): Promise<Payment> {
    if (!dto.rideId) {
      throw new BadRequestException('rideId est obligatoire');
    }
    if (!dto.method) {
      throw new BadRequestException('method est obligatoire');
    }

    // ✅ 1) BLOQUER DOUBLE PAIEMENT (pending ou completed)
    const existing = await this.paymentRepo.findOne({
      where: {
        rideId: dto.rideId,
        status: In([PaymentStatus.PENDING, PaymentStatus.COMPLETED]),
      },
    });

    if (existing) {
      throw new BadRequestException(
        'Un paiement existe déjà pour cette course',
      );
    }

    const ride = await this.rideRepo.findOne({
      where: { id: dto.rideId },
    });
    if (!ride) {
      throw new NotFoundException('Course introuvable pour ce paiement');
    }

    // ✅ 2) Interdire de payer une course non terminée
    if (ride.status !== RideStatus.COMPLETED || ride.finalPrice == null) {
      throw new BadRequestException(
        'La course doit être terminée avec un prix final pour être payée',
      );
    }

    const amount = this.normalizeMoney(dto.amount);
    if (amount <= 0) {
      throw new BadRequestException('Le montant doit être > 0');
    }

    // ✅ 3) Vérifier que amount ≈ finalPrice (tolérance 0,01)
    const finalPrice = this.normalizeMoney(ride.finalPrice);
    if (finalPrice > 0 && Math.abs(amount - finalPrice) > 0.01) {
      throw new BadRequestException(
        `Montant invalide. Attendu: ${finalPrice.toFixed(2)} XOF`,
      );
    }

    let user: User | null = null;
    if (dto.userId) {
      user = await this.userRepo.findOne({ where: { id: dto.userId } });
      if (!user) {
        throw new NotFoundException('Utilisateur (passager) introuvable');
      }
    }

    let driver: Driver | null = null;
    if (dto.driverId) {
      driver = await this.driverRepo.findOne({
        where: { id: dto.driverId },
      });
      if (!driver) {
        throw new NotFoundException('Chauffeur introuvable');
      }
    }

    // Cohérence avec ton Ride entity
    if (user && ride.passengerId !== user.id) {
      throw new BadRequestException(
        'userId ne correspond pas au passager de la course',
      );
    }
    if (driver && ride.driverId && ride.driverId !== driver.id) {
      throw new BadRequestException(
        'driverId ne correspond pas au chauffeur de la course',
      );
    }

    const payment = this.paymentRepo.create({
      ride,
      rideId: ride.id,

      user: user ?? null,
      userId: user?.id ?? null,

      driver: driver ?? null,
      driverId: driver?.id ?? null,

      amount: this.toMoneyString(amount),
      method: dto.method,
      currency: dto.currency ?? 'XOF',

      status: PaymentStatus.PENDING,
      transactionId: null,
      notes: dto.notes ?? null,
    });

    return this.paymentRepo.save(payment);
  }

  // ======== READ ========
  async findAll(): Promise<Payment[]> {
    return this.paymentRepo.find({
      relations: ['ride', 'user', 'driver'],
      order: { createdAt: 'DESC' },
    });
  }

  async findByUser(userId: string): Promise<Payment[]> {
    return this.paymentRepo.find({
      where: { userId },
      relations: ['ride', 'user', 'driver'],
      order: { createdAt: 'DESC' },
    });
  }

  async findByDriver(driverId: string): Promise<Payment[]> {
    return this.paymentRepo.find({
      where: { driverId },
      relations: ['ride', 'user', 'driver'],
      order: { createdAt: 'DESC' },
    });
  }

  async findByRide(rideId: string): Promise<Payment[]> {
    return this.paymentRepo.find({
      where: { rideId },
      relations: ['ride', 'user', 'driver'],
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(
    id: string,
    options?: FindOneOptions<Payment>,
  ): Promise<Payment> {
    const payment = await this.paymentRepo.findOne({
      where: { id },
      relations: ['ride', 'user', 'driver'],
      ...options,
    });

    if (!payment) {
      throw new NotFoundException(`Paiement ${id} introuvable`);
    }
    return payment;
  }

  // ======== UPDATE (safe) ========
  async update(id: string, dto: UpdatePaymentDto): Promise<Payment> {
    const payment = await this.findOne(id);

    if (dto.amount !== undefined) {
      const amount = this.normalizeMoney(dto.amount);
      if (amount <= 0) {
        throw new BadRequestException('Le montant doit être > 0');
      }
      payment.amount = this.toMoneyString(amount);
    }

    if (dto.method !== undefined) {
      payment.method = dto.method;
    }

    if (dto.currency !== undefined) {
      payment.currency = dto.currency;
    }

    if (dto.notes !== undefined) {
      payment.notes = dto.notes ?? null;
    }

    return this.paymentRepo.save(payment);
  }

  // ======== COMPLETE ========
  async completePayment(
    id: string,
    transactionId?: string,
  ): Promise<Payment> {
    return this.connection.transaction(async (manager: EntityManager) => {
      const payment = await manager.findOne(Payment, {
        where: { id },
        lock: { mode: 'pessimistic_write' },
      });

      if (!payment) {
        throw new NotFoundException(`Paiement ${id} introuvable`);
      }

      if (payment.status !== PaymentStatus.PENDING) {
        throw new BadRequestException(
          'Ce paiement ne peut pas être complété (déjà traité)',
        );
      }

      payment.status = PaymentStatus.COMPLETED;
      if (transactionId) payment.transactionId = transactionId;

      const amount = this.normalizeMoney(payment.amount);

      // Créditer driver
      if (payment.driverId) {
        const driver = await manager.findOne(Driver, {
          where: { id: payment.driverId },
          lock: { mode: 'pessimistic_write' },
        });
        if (!driver) throw new NotFoundException('Chauffeur introuvable');

        const newBal = this.addMoney(driver.walletBalance, amount);
        this.setWalletBalance(driver, newBal);
        await manager.save(driver);
      }

      // Débiter user (optionnel)
      if (payment.userId) {
        const user = await manager.findOne(User, {
          where: { id: payment.userId },
          lock: { mode: 'pessimistic_write' },
        });
        if (!user) throw new NotFoundException('Utilisateur introuvable');

        const newBal = this.subMoney(user.walletBalance, amount);
        this.setWalletBalance(user, newBal);
        await manager.save(user);
      }

      return manager.save(payment);
    });
  }

  // ======== FAIL ========
  async failPayment(id: string, reason?: string): Promise<Payment> {
    const payment = await this.findOne(id);

    if (payment.status !== PaymentStatus.PENDING) {
      throw new BadRequestException(
        'Ce paiement ne peut pas échouer (il est déjà traité)',
      );
    }

    payment.status = PaymentStatus.FAILED;
    if (reason) payment.notes = reason;

    return this.paymentRepo.save(payment);
  }

  // ======== REFUND ========
  async refundPayment(id: string): Promise<Payment> {
    return this.connection.transaction(async (manager: EntityManager) => {
      const payment = await manager.findOne(Payment, {
        where: { id },
        lock: { mode: 'pessimistic_write' },
      });

      if (!payment) {
        throw new NotFoundException(`Paiement ${id} introuvable`);
      }

      if (payment.status !== PaymentStatus.COMPLETED) {
        throw new BadRequestException(
          'Seuls les paiements complétés peuvent être remboursés',
        );
      }

      const amount = this.normalizeMoney(payment.amount);

      // Débiter driver
      if (payment.driverId) {
        const driver = await manager.findOne(Driver, {
          where: { id: payment.driverId },
          lock: { mode: 'pessimistic_write' },
        });
        if (!driver) throw new NotFoundException('Chauffeur introuvable');

        const newBal = this.subMoney(driver.walletBalance, amount);
        this.setWalletBalance(driver, newBal);
        await manager.save(driver);
      }

      // Créditer user
      if (payment.userId) {
        const user = await manager.findOne(User, {
          where: { id: payment.userId },
          lock: { mode: 'pessimistic_write' },
        });
        if (!user) throw new NotFoundException('Utilisateur introuvable');

        const newBal = this.addMoney(user.walletBalance, amount);
        this.setWalletBalance(user, newBal);
        await manager.save(user);
      }

      payment.status = PaymentStatus.REFUNDED;
      return manager.save(payment);
    });
  }

  // ======== MOCK (DEV) ========
  async mockComplete(id: string): Promise<Payment> {
    const fakeTx = `MOCK-${Date.now()}`;
    return this.completePayment(id, fakeTx);
  }

  async mockFail(id: string, reason?: string): Promise<Payment> {
    return this.failPayment(id, reason ?? 'Mock payment failed');
  }

  // ======== REMOVE ========
  async remove(id: string): Promise<void> {
    const payment = await this.findOne(id);

    if (payment.status !== PaymentStatus.PENDING) {
      throw new BadRequestException(
        'Impossible de supprimer un paiement déjà traité',
      );
    }

    await this.paymentRepo.remove(payment);
  }
}
