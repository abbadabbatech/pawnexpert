import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn } from 'typeorm';

export enum ItemStatus {
    PLEDGED = 'pledged',   // Active Loan
    IN_STOCK = 'in_stock', // Owned by shop (Buy or Forfeit)
    SOLD = 'sold',         // Sold to customer
    FORFEITED = 'forfeited', // Loan defaulted, waiting to be moved to stock? Or just a state.
    // Usually PLEDGED -> FORFEITED -> IN_STOCK (or PULL) -> SOLD
}

@Entity('items')
export class Item {
    @PrimaryGeneratedColumn('uuid')
    id!: string;

    @Column()
    shopId!: string;

    @Column()
    description!: string;

    @Column({ nullable: true })
    category?: string;

    @Column({ nullable: true })
    make?: string;

    @Column({ nullable: true })
    model?: string;

    @Column({ nullable: true })
    serialNumber?: string;

    @Column({ nullable: true })
    condition?: string; // New, Used, Damaged, etc.

    @Column('text', { array: true, nullable: true })
    images?: string[];

    @Column({
        type: 'enum',
        enum: ItemStatus,
        default: ItemStatus.IN_STOCK // Default logic might vary, but safe default
    })
    status!: ItemStatus;

    @CreateDateColumn()
    createdAt!: Date;

    @UpdateDateColumn()
    updatedAt!: Date;
}
