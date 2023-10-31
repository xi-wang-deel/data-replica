-- fact_cards_rfis.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        -- IDs
        card_rfi_id,
        card_user_id,
        external_id,

        -- Strings
        external_service,
        type,
        description,
        remarks,

        -- Numerics

        -- Booleans
        is_mandatory,
        is_provided,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ ref('stg_deel_cards__request_for_informations') }}
)

select *
from final
