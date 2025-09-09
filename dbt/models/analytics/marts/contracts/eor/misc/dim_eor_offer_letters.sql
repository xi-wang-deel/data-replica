-- dim_eor_offer_letters.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- Primary Key
        offer_letter_id,

        -- IDs
        offer_letter_rejection_id,
        offer_letter_option_id,
        organization_id,
        contract_id,

        -- Strings
        file_key,
        status,
        experience,
        rejection_reason,
        hide_fields,
        logo_url,
        cancel_reason,

        -- Numerics

        -- Booleans

        -- Dates

        -- Semi-structured data

        -- Other
        expires_at,
        created_at,
        updated_at

    from {{ ref('int_eor_offer_letters') }}
)

select *
from final
