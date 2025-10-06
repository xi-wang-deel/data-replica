-- fact_deel_liability_report_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'deel_liability_report_item_id',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        deel_liability_report_item_id,
        deel_liability_report_id,
        third_party_id,
        payroll_event_id,
        payroll_package_id,

        -- Strings
        payroll_event_version,
        third_party_name,
        third_party_payer,
        reference1,
        reference2,
        beneficiary_reference,

        -- Numerics
        amount,

        -- Booleans
        is_last_payroll_event_version,

        -- Dates
        liability_item_due_date,

        -- Timestamps
        liability_report_created_at

        -- Semi-structured data

    from {{ ref('int_deel_liability_report_items') }}
)

select *
from final
