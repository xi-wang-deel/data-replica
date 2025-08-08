-- stg_deel_public__my_sales_bookings_modifiers

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as my_sales_booking_id,
        credit_id,
        is_credited,
        is_signed,
        is_synced,
        is_payment_initiated,
        has_valid_contract,
        crediting_month,
        credit_at as crediting_date,
        company_name,
        prepaid_contract_ids,
        quote_payment_frequency,
        first_payment_date,
        first_contract_created_date,
        opportunity_id,
        organization_id,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_sor,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        years_total,
        total_sor,
        total_core,
        total_products, 
        multiplier,
        modified_credit,
        multi_year_modified_credit,
        credited_owner_name,
        crediting_owner_type as credited_owner_type,
        credited_owner_id,
        credited_owner_email,
        is_audited,
        created_at,
        updated_at

    from {{ source('deel_public', 'my_sales_booking_modifiers') }}
    where _fivetran_deleted = false
)

select *
from final