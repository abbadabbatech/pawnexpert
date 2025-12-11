import { Controller, Get, Post, Body, Query, Param } from '@nestjs/common';
import { ItemService } from './item.service';
import { CreateItemDto } from './create-item.dto';
import { Item } from './item.entity';

@Controller('items')
export class ItemController {
    constructor(private readonly itemService: ItemService) { }

    @Post()
    async create(@Body() createItemDto: CreateItemDto): Promise<Item> {
        return await this.itemService.create(createItemDto);
    }

    @Get()
    async findAll(@Query('shopId') shopId: string, @Query('query') query: string): Promise<Item[]> {
        if (!shopId) return [];
        if (query) {
            return await this.itemService.search(shopId, query);
        }
        return await this.itemService.findAll(shopId);
    }
}
