-- stg_snowflake_public_deel__contract_items.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        contract_number,

        -- Strings
        organization_name,
        contract_item,
        currency,


        -- Numerics
        amount,

        -- Booleans

        -- Dates
        start_date,
        end_date,
        expiration_date,

        -- Timestamp
        contract_modified_date

    from {{ source('snowflake_org_usage', 'contract_items') }}
)

select *
from final
