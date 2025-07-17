-- netsuite_customers

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        customer_id,
        external_id,
        custentity_deel_legacy_id,

        -- Strings
        details_external_id,
        external_id_type,
        name,
        company_name,
        email,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ ref('stg_netsuite_deel__customer') }}
)

select *
from final
