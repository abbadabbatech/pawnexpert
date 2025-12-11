import { IsNotEmpty, IsString, IsEnum, MinLength, IsOptional } from 'class-validator';
import { UserRole } from './user.entity';

export class CreateUserDto {
    @IsString()
    @IsNotEmpty()
    username!: string;

    @IsString()
    @IsNotEmpty()
    @MinLength(6)
    password!: string;

    @IsString()
    @IsNotEmpty()
    name!: string;

    @IsEnum(UserRole)
    @IsOptional()
    role?: UserRole;
}
