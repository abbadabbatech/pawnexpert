export class CreateTenantDto {
    shopId: string;
    name: string;
    address: string;
    city: string;
    state: string;
    zip: string;
    phone: string;
    email: string;
    federalTaxId?: string;
    stateTaxId?: string;
    salesTaxConfig?: any;
}
