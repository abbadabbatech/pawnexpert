import { Controller, Get, Post, Body, Query, Param } from '@nestjs/common';
import { TransactionService } from './transaction.service';
import { CreateTransactionDto } from './create-transaction.dto';
import { Transaction } from './transaction.entity';

@Controller('transactions')
export class TransactionController {
    constructor(private readonly transactionService: TransactionService) { }

    @Post()
    async create(@Body() createTransactionDto: CreateTransactionDto): Promise<Transaction> {
        return await this.transactionService.create(createTransactionDto);
    }

    @Get()
    async findAll(@Query('shopId') shopId: string): Promise<Transaction[]> {
        if (!shopId) return [];
        return await this.transactionService.findAll(shopId);
    }

    @Get(':id')
    async findOne(@Param('id') id: string): Promise<Transaction | null> {
        return await this.transactionService.findOne(id);
    }
}
