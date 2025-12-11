import { Controller, Get, Post, Body, Query, Param } from '@nestjs/common';
import { CustomerService } from './customer.service';
import { CreateCustomerDto } from './create-customer.dto';
import { Customer } from './customer.entity';

@Controller('customers')
export class CustomerController {
    constructor(private readonly customerService: CustomerService) { }

    @Post()
    async create(@Body() createCustomerDto: CreateCustomerDto): Promise<Customer> {
        return await this.customerService.create(createCustomerDto);
    }

    @Get()
    async findAll(@Query('shopId') shopId: string, @Query('query') query: string): Promise<Customer[]> {
        if (!shopId) {
            // In a real app, we might extract shopId from the User's session/token or Tenant header.
            // For now, require it in the query string.
            return [];
        }

        if (query) {
            return await this.customerService.search(shopId, query);
        }
        return await this.customerService.findAll(shopId);
    }

    @Get(':id')
    async findOne(@Param('id') id: string): Promise<Customer | null> {
        return await this.customerService.findOne(id);
    }
}
