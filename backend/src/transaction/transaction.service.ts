import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { Transaction } from './transaction.entity';
import { CreateTransactionDto } from './create-transaction.dto';
import { Item } from '../item/item.entity';

@Injectable()
export class TransactionService {
    constructor(
        @InjectRepository(Transaction)
        private transactionRepository: Repository<Transaction>,
        @InjectRepository(Item)
        private itemRepository: Repository<Item>,
    ) { }

    async create(createTransactionDto: CreateTransactionDto): Promise<Transaction> {
        // Fetch Items
        const items = await this.itemRepository.findBy({
            id: In(createTransactionDto.itemIds),
        });

        // Create Transaction
        const transaction = this.transactionRepository.create({
            ...createTransactionDto,
            items: items,
        });

        return await this.transactionRepository.save(transaction);
    }

    async findAll(shopId: string): Promise<Transaction[]> {
        return await this.transactionRepository.find({
            where: { shopId },
            relations: ['items', 'customer'],
            order: { createdAt: 'DESC' }
        });
    }

    async findOne(id: string): Promise<Transaction | null> {
        return await this.transactionRepository.findOne({
            where: { id },
            relations: ['items', 'customer'],
        });
    }
}
