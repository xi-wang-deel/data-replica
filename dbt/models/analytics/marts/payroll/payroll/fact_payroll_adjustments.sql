-- fact_payroll_adjustments

{{ config(
    materialized = 'view',
    unique_key = 'payroll_adjustments_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- Ids
        payroll_adjustments_id,
        payroll_adjustments_public_id,
        contract_id,
        category_id,
        payroll_event_id,


        -- Strings
        title,
        description,
        status,
        app_name,
        logo_url,

        -- Numerics
        amount,

        -- Booleans

        -- Timestamps
        date_of_adjustment,
        created_at,
        updated_at

        -- Semi structured data

    from {{ ref('stg_deel_public__payroll_adjustments') }}
)

select *
from final
