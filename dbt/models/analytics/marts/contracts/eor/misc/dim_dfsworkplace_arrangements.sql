-- dim_dfsworkplace_arrangements

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select
        -- Primary Key
        dfsworkplace_arrangement_id,

        -- IDs
        contract_id,
        organization_id,

        -- Strings
        work_site,
        workplace_arrangement_type,
        tax,
        job_category,
        frequency,

        -- Numerics
        working_days_per_month,
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_public__dfsworkplace_arrangements') }}
)

select *
from final
