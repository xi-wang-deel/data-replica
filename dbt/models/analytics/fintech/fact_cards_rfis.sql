-- fact_cards_rfis.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        card_rfi_id,
        card_user_id,
        external_id,
        external_service,
        type,
        description,
        remarks,
        is_mandatory,
        is_provided,
        created_at,
        updated_at
    from {{ ref('stg_deel_cards__request_for_informations') }}
)

select *
from final
