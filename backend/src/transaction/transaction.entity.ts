import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn, ManyToOne, ManyToMany, JoinTable, JoinColumn } from 'typeorm';
import { Customer } from '../customer/customer.entity';
import { Item } from '../item/item.entity';

export enum TransactionType {
    PAWN = 'pawn',       // New Loan
    BUY = 'buy',         // Shop buys from Customer
    SELL = 'sell',       // Shop sells to Customer
    REDEEM = 'redeem',   // Customer pays back Loan
    RENEW = 'renew',     // Customer pays interest to extend date
    VOID = 'void'
}

export enum TransactionStatus {
    OPEN = 'open',       // Active Loan
    CLOSED = 'closed',   // Paid off / Sold / Finalized
    DEFAULTED = 'defaulted', // Loan expired
    VOIDED = 'voided'
}

@Entity('transactions')
export class Transaction {
    @PrimaryGeneratedColumn('uuid')
    id!: string;

    @Column()
    shopId!: string;

    @Column({
        type: 'enum',
        enum: TransactionType
    })
    type!: TransactionType;

    @Column({
        type: 'enum',
        enum: TransactionStatus,
        default: TransactionStatus.OPEN
    })
    status!: TransactionStatus;

    // Customer Relation
    @Column({ nullable: true })
    customerId?: string;

    @ManyToOne(() => Customer)
    @JoinColumn({ name: 'customerId' })
    customer?: Customer;

    // Items Relation (Many items per transaction)
    @ManyToMany(() => Item)
    @JoinTable({
        name: 'transaction_items', // Custom join table name
        joinColumn: { name: 'transactionId', referencedColumnName: 'id' },
        inverseJoinColumn: { name: 'itemId', referencedColumnName: 'id' }
    })
    items!: Item[];

    // Financials
    @Column('decimal', { precision: 10, scale: 2 })
    principalAmount!: number; // Loan Amount or Price

    @Column('decimal', { precision: 10, scale: 2, default: 0 })
    interestRate!: number; // Percentage (e.g. 20.00 for 20%)

    @Column('decimal', { precision: 10, scale: 2, default: 0 })
    setupFee!: number;

    @Column('decimal', { precision: 10, scale: 2, default: 0 })
    storageFee!: number;

    @Column('decimal', { precision: 10, scale: 2, default: 0 })
    totalAmount!: number; // Calc: Principal + Fees (Initial)

    // Dates
    @Column({ type: 'date', nullable: true })
    dueDate?: string; // For Loans

    @Column({ type: 'date', nullable: true })
    originalDueDate?: string; // For Renewals tracking

    @Column({ type: 'timestamp', nullable: true })
    finalizedAt?: Date;

    @Column({ type: 'text', nullable: true })
    notes?: string;

    @CreateDateColumn()
    createdAt!: Date;

    @UpdateDateColumn()
    updatedAt!: Date;
}
