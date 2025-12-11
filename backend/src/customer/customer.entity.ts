import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn } from 'typeorm';

@Entity('customers')
export class Customer {
    @PrimaryGeneratedColumn('uuid')
    id!: string;

    @Column()
    shopId!: string; // Tenant isolation

    @Column()
    firstName!: string;

    @Column()
    lastName!: string;

    @Column({ type: 'date' })
    dateOfBirth!: string; // TypeORM handles date strings well for 'date' type

    // Contact
    @Column()
    address!: string;

    @Column()
    city!: string;

    @Column()
    state!: string;

    @Column()
    zip!: string;

    @Column()
    phone!: string;

    @Column({ nullable: true })
    email?: string;

    // ID Details
    @Column()
    idType!: string; // Driver's License, Passport, etc.

    @Column()
    idNumber!: string;

    @Column()
    idIssuer!: string; // e.g. "FL", "USA"

    @Column({ type: 'date', nullable: true })
    idExpiryDate?: string;

    // Physical Description (Required by law in many places)
    @Column({ nullable: true })
    height?: string; // e.g. "5'10""

    @Column({ nullable: true })
    weight?: string; // e.g. "180 lbs"

    @Column({ nullable: true })
    eyeColor?: string;

    @Column({ nullable: true })
    hairColor?: string;

    @Column({ nullable: true })
    race?: string;

    @Column({ nullable: true })
    sex?: string;

    @Column({ type: 'text', array: true, default: [] }) // Note: 'text' array works in Postgres. For sqlite it might need simple JSON or just 'simple-array'
    // Since we use 'postgres' via TypeORM, 'text' array is fine. If we used SQLite for dev, 'simple-array' is safer.
    // Let's use 'simple-array' for broader compatibility if DB changes, or 'json' if supported.
    // Simple array is csv string under the hood. 
    @Column('simple-array', { nullable: true })
    images?: string[]; // URLs or Base64 paths

    @CreateDateColumn()
    createdAt!: Date;

    @UpdateDateColumn()
    updatedAt!: Date;
}
