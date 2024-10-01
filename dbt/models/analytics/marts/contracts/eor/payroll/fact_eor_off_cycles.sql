-- fact_eor_off_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        -- IDs
        eor_off_cycle_id,
        contract_id,
        invoice_id,
        payroll_event_external_id,

        -- Strings
        type,
        invoice_type,
        status,

        -- Numerics
        -- Booleans
        has_upfront_adjustment_invoice,

        -- Dates
        -- Timestamps
        due,
        created_at,
        updated_at,
        deleted_at

    from
        {{ ref('stg_deel_public__off_cycles') }}
)

select *
from final
