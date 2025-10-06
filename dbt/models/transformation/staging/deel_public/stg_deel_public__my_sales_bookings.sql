-- stg_deel_public__my_sales_bookings.sql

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
        organization_id::string as organization_id,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_sor,
        try_to_number(year_1::varchar) as year_1,
        try_to_number(year_2::varchar) as year_2,
        try_to_number(year_3::varchar) as year_3,
        try_to_number(year_4::varchar) as year_4,
        try_to_number(year_5::varchar) as year_5,
        coalesce(snowflake_raw:"CREDITED_OWNER_ID"::string, snowflake_raw:"CREDITING_OWNER_ID"::string) as crediting_owner_id,
        coalesce(snowflake_raw:"CREDITED_OWNER_JOB_TITLE"::string, snowflake_raw:"CREDITING_OWNER_JOB_TITLE"::string) as crediting_owner_job_title,
        credited_owner_name,
        crediting_owner_type,
        credited_owner_email,
        is_audited,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Originals in case of audit changes
        snowflake_raw:"CREDITING_MONTH"::string as original_crediting_month,
        snowflake_raw:"PRODUCT_CREDIT_TYPE"::string as original_product_credit_type,
        try_cast(snowflake_raw:"YEAR_1"::text as float) as original_year_1,
        try_cast(snowflake_raw:"YEAR_2"::text as float) as original_year_2,
        try_cast(snowflake_raw:"YEAR_3"::text as float) as original_year_3,
        try_cast(snowflake_raw:"YEAR_4"::text as float) as original_year_4,
        try_cast(snowflake_raw:"YEAR_5"::text as float) as original_year_5

    from {{ source('deel_public_stream', 'my_sales_bookings') }}
    where "_meta/op" != 'd' and deleted_at is null
)

select *
from final
