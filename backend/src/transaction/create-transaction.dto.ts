import { IsString, IsNotEmpty, IsOptional, IsEnum, IsNumber, IsDateString, IsUUID, IsArray } from 'class-validator';
import { TransactionType, TransactionStatus } from './transaction.entity';

export class CreateTransactionDto {
    @IsString()
    @IsNotEmpty()
    shopId!: string;

    @IsEnum(TransactionType)
    @IsNotEmpty()
    type!: TransactionType;

    @IsEnum(TransactionStatus)
    @IsOptional()
    status?: TransactionStatus;

    @IsUUID()
    @IsNotEmpty()
    customerId!: string;

    @IsArray()
    @IsUUID('4', { each: true })
    @IsNotEmpty()
    itemIds!: string[]; // Pass IDs to link

    @IsNumber()
    @IsNotEmpty()
    principalAmount!: number;

    @IsNumber()
    @IsOptional()
    interestRate?: number;

    @IsNumber()
    @IsOptional()
    setupFee?: number;

    @IsNumber()
    @IsOptional()
    storageFee?: number;

    @IsNumber()
    @IsOptional()
    totalAmount?: number;

    @IsDateString()
    @IsOptional()
    dueDate?: string;

    @IsString()
    @IsOptional()
    notes?: string;
}
