import { Column, CreateDateColumn, Entity, PrimaryGeneratedColumn } from 'typeorm';

export type UserRole = 'client' | 'driver' | 'admin';

@Entity()
export class User {
  @PrimaryGeneratedColumn()
  id: number;

  @Column({ unique: true })
  phone: string;

  @Column({ type: 'varchar', length: 20, default: 'client' })
  role: UserRole;

  @CreateDateColumn()
  createdAt: Date;
}
