import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Item } from './item.entity';
import { CreateItemDto } from './create-item.dto';

@Injectable()
export class ItemService {
    constructor(
        @InjectRepository(Item)
        private itemRepository: Repository<Item>,
    ) { }

    async create(createItemDto: CreateItemDto): Promise<Item> {
        const item = this.itemRepository.create(createItemDto);
        return await this.itemRepository.save(item);
    }

    async findAll(shopId: string): Promise<Item[]> {
        return await this.itemRepository.find({ where: { shopId } });
    }

    async findOne(id: string): Promise<Item | null> {
        return await this.itemRepository.findOne({ where: { id } });
    }

    async search(shopId: string, query: string): Promise<Item[]> {
        return await this.itemRepository
            .createQueryBuilder('item')
            .where('item.shopId = :shopId', { shopId })
            .andWhere(
                '(LOWER(item.description) LIKE LOWER(:query) OR item.make LIKE :query OR item.model LIKE :query OR item.serialNumber LIKE :query)',
                { query: `%${query}%` },
            )
            .getMany();
    }
}
