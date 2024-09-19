-- fact_g2n_input_variances.sql

{{ config(
    materialized = 'table',
    unique_key = 'g2n_input_variance_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (

    select -- IDs
        g2n_input_variance_id,
        g2n_report_id,
        payroll_event_id,
        contract_id,

        -- Strings
        category,
        sub_category,
        employee_status,
        status,

        -- Numerics
        g2n_value,
        input_value,
        difference,
        percentual_difference,

        -- Booleans

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data
    from {{ ref('stg_deel_payroll_g2n__g2n_input_variances') }}
)

select *
from final
