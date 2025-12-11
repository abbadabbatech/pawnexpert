import { Entity, Column, PrimaryGeneratedColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';

@Entity({ schema: 'public', name: 'tenants' })
export class Tenant {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column({ unique: true })
    shopId: string; // The schema name slug (e.g., 'shop_123')

    @Column()
    name: string; // Store name

    @Column()
    address: string;

    @Column()
    city: string;

    @Column()
    state: string;

    @Column()
    zip: string;

    @Column()
    phone: string;

    @Column()
    email: string;

    @Column({ nullable: true })
    federalTaxId: string;

    @Column({ nullable: true })
    stateTaxId: string;

    @Column('jsonb', { nullable: true })
    salesTaxConfig: any; // e.g. { rate: 0.07, state: 'FL' }

    @CreateDateColumn()
    createdAt: Date;

    @UpdateDateColumn()
    updatedAt: Date;
}
