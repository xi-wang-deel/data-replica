-- dim_card_user.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_cards',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        card_user_id,
        contractor_id,
        service_id,
        billing_address_id,
        delivery_address_id,
        customer_hash_id,

        -- Strings
        first_name,
        last_name,
        nationality,
        email,
        mobile,
        country_code,
        compliance_status,

        -- Numerics

        -- Booleans
        is_active,
        is_verified,

        -- Dates

        -- Timestamps
        date_of_birth,
        created_at,
        updated_at,
        tnc_accepted_at

        -- Semi-structured data

    from {{ ref('stg_deel_cards__users') }}
)

select *
from final
