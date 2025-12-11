import { IsString, IsNotEmpty, IsOptional, IsDateString, IsEmail } from 'class-validator';

export class CreateCustomerDto {
    @IsString()
    @IsNotEmpty()
    shopId!: string;

    @IsString()
    @IsNotEmpty()
    firstName!: string;

    @IsString()
    @IsNotEmpty()
    lastName!: string;

    @IsDateString()
    @IsNotEmpty()
    dateOfBirth!: string;

    @IsString()
    @IsNotEmpty()
    address!: string;

    @IsString()
    @IsNotEmpty()
    city!: string;

    @IsString()
    @IsNotEmpty()
    state!: string;

    @IsString()
    @IsNotEmpty()
    zip!: string;

    @IsString()
    @IsNotEmpty()
    phone!: string;

    @IsEmail()
    @IsOptional()
    email?: string;

    @IsString()
    @IsNotEmpty()
    idType!: string;

    @IsString()
    @IsNotEmpty()
    idNumber!: string;

    @IsString()
    @IsNotEmpty()
    idIssuer!: string;

    @IsDateString()
    @IsOptional()
    idExpiryDate?: string;

    @IsString()
    @IsOptional()
    height?: string;

    @IsString()
    @IsOptional()
    weight?: string;

    @IsString()
    @IsOptional()
    eyeColor?: string;

    @IsString()
    @IsOptional()
    hairColor?: string;

    @IsString()
    @IsOptional()
    race?: string;

    @IsString()
    @IsOptional()
    sex?: string;

    @IsOptional()
    @IsString({ each: true })
    images?: string[];
}
