-- dim_card_user.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['fintech', 'hourly']
) }}

with final as (
    select
        card_user_id,
        contractor_id,
        service_id,
        billing_address_id,
        delivery_address_id,
        first_name,
        last_name,
        integrations,
        date_of_birth,
        nationality,
        email,
        mobile,
        country_code,
        is_active,
        is_verified,
        integrations['NIUM']['complianceStatus']::varchar as nium_compliance_status,
        integrations['NIUM']['customerHashId']::varchar as customer_hash_id,
        created_at,
        updated_at
    from {{ ref('stg_deel_cards__users') }}
)

select *
from final
