import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Customer } from './customer.entity';
import { CreateCustomerDto } from './create-customer.dto';

@Injectable()
export class CustomerService {
    constructor(
        @InjectRepository(Customer)
        private customerRepository: Repository<Customer>,
    ) { }

    async create(createCustomerDto: CreateCustomerDto): Promise<Customer> {
        const customer = this.customerRepository.create(createCustomerDto);
        return await this.customerRepository.save(customer);
    }

    async findAll(shopId: string): Promise<Customer[]> {
        return await this.customerRepository.find({ where: { shopId } });
    }

    async findOne(id: string): Promise<Customer | null> {
        return await this.customerRepository.findOne({ where: { id } });
    }

    async search(shopId: string, query: string): Promise<Customer[]> {
        // Basic case-insensitive search on name or ID or Phone
        return await this.customerRepository
            .createQueryBuilder('customer')
            .where('customer.shopId = :shopId', { shopId })
            .andWhere(
                '(LOWER(customer.firstName) LIKE LOWER(:query) OR LOWER(customer.lastName) LIKE LOWER(:query) OR customer.phone LIKE :query OR customer.idNumber LIKE :query)',
                { query: `%${query}%` },
            )
            .getMany();
    }
}
