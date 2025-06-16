-- fact_payroll_tax_report_job_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payroll_tax_report_job_item_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
    -- IDs
        payroll_tax_report_job_item_id,
        payroll_tax_report_job_id,
        payroll_reconciliation_id,
        tax_id,
        payroll_event_id,
        legal_entity_id,
        legal_entity_public_id,

        -- Strings
        tax_report_status,
        vendor,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_employment__payroll_tax_report_job_items') }}
)

select *
from final