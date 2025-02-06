-- peo_variable_compensation.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    unique_key = 'peo_variable_compensation_id',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        peo_variable_compensation_id,
        peo_contract_id,
        variable_compensation_public_id,
        organization_id,

        -- Strings
        variable_compensation_title,
        incentive_plan_details,
        rate_type,
        timeline,

        -- Numerics
        compensation_amount,

        -- Booleans
        has_incentive_plan,

        -- Dates
        effective_date,

        -- Timestamps
        created_at,
        updated_at,
        fivetran_synced

    from {{ ref('stg_deel_peo__peo_variable_compensations') }}
)

select *
from final
