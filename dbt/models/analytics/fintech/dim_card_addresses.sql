-- dim_card_addresses.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["fintech", "hourly"]
) }}

with final as (
    select
        address_id,
        country,
        zip_code,
        address1,
        address2,
        city,
        state
    from {{ ref('stg_deel_cards__addresses') }}

)

select *
from final
