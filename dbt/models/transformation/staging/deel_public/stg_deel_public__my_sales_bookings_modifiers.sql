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
        crediting_month::timestamp_tz as crediting_month,
        credit_at::timestamp_tz as crediting_date,
        company_name,
        prepaid_contract_ids,
        quote_payment_frequency,
        first_payment_date::timestamp_tz as first_payment_date,
        first_contract_created_date::timestamp_tz as first_contract_created_date,
        opportunity_id,
        organization_id,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_sor,
        try_to_number(year_1::varchar) as year_1,
        try_to_number(year_2::varchar) as year_2,
        try_to_number(year_3::varchar) as year_3,
        try_to_number(year_4::varchar) as year_4,
        try_to_number(year_5::varchar) as year_5,
        try_to_number(years_total::varchar) as years_total,
        total_sor,
        total_core,
        total_products,
        try_to_number(multiplier::varchar) as multiplier,
        try_to_number(modified_credit::varchar) as modified_credit,
        try_to_number(multi_year_modified_credit::varchar) as multi_year_modified_credit,
        credited_owner_name,
        crediting_owner_type as credited_owner_type,
        credited_owner_id,
        credited_owner_email,
        is_audited,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'my_sales_booking_modifiers') }}
    where "_meta/op" != 'd'
)

select *
from final
