-- fact_deel_liability_report_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'deel_liability_report_item_id',
    tags = ['hourly']
) }}

with last_payroll_version as (
    select
        payroll_event_id,
        max(payroll_event_version) as last_payroll_event_version
    from {{ ref('stg_deel_employment__deel_liabilities_reports') }}
    group by payroll_event_id
),

final as (
    select
        -- IDs
        items.deel_liability_report_item_id,
        items.deel_liability_report_id,
        items.third_party_id,
        reports.payroll_event_id,
        reports.payroll_package_id,

        -- Strings
        reports.payroll_event_version,
        items.third_party_name,
        items.third_party_payer,
        items.reference1,
        items.reference2,
        items.beneficiary_reference,

        -- Numerics
        items.amount,

        -- Booleans
        lpv.last_payroll_event_version = reports.payroll_event_version as is_last_payroll_event_version,

        -- Dates
        items.liability_item_due_date,

        -- Timestamps
        reports.liability_report_created_at

        -- Semi-structured data

    from {{ ref('stg_deel_employment__deel_liabilities_report_items') }} as items
        left join {{ ref('stg_deel_employment__deel_liabilities_reports') }} as reports
            on items.deel_liability_report_id = reports.deel_liability_report_id
        left join last_payroll_version as lpv
            on reports.payroll_event_id = lpv.payroll_event_id
)

select *
from final
