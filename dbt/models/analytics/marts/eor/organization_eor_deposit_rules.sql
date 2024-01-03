-- organization_eor_deposit_rules.sql

{{
  config(
    materialized = 'table',
    unique_key = 'eor_deposit_unique_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (

    select

        -- Primary Key
        eor_deposit_unique_id,

        -- IDs
        organization_id,

        -- Strings
        organization_name,
        country,
        exception_type,

        -- Numerics
        exception_months,
        num_contracts,

        --Timestamps
        exception_added_at

    from {{ ref('int_organization_eor_deposit_rules') }}
)

select *
from final
