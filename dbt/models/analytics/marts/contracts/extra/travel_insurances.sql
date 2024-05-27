-- travel_insurances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        travel_insurance_id,
        public_id,
        hris_profile_id,
        contract_id,

        -- Strings
        pricing_plan,
        status,

        -- Numerics

        -- Booleans

        -- Dates
        next_invoicing_date,

        -- Timestamps
        activated_at,
        created_at,
        cancelled_at

    from {{ ref('stg_deel_public__travel_insurances') }}
)

select *
from final
