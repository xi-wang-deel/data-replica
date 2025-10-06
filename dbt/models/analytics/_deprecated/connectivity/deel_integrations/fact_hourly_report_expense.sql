{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with expense_report as (
    select *
    from {{ ref('stg_deel_public__hourly_report_expense') }}
),

expense_integration as (
    select *
    from {{ ref('fact_resources_expense') }}
),

integration_activity as (
    select *
    from {{ ref('fact_integrations_activity') }}
    where category = 'expense management'
),

fact_contracts as (
    select *
    from {{ ref('int_contracts') }}
),

final as (
    select
        -- Primary Key
        expense_report.hourly_report_id,
        -- Foreign Keys
        expense_report.contract_id,
        expense_report.invoice_id,
        fact_contracts.organization_id,
        -- Strings
        fact_contracts.name as organization_name,
        expense_report.status,
        -- Numerics
        -- Booleans
        iff(expense_integration.hourly_report_id is null, false, true) as is_via_integration,
        iff(integration_activity.organization_id is null, false, true) as has_active_expense_integration,
        -- Dates
        -- Timestamps
        expense_report.reported_at,
        expense_report.deleted_at
        -- Semi-structured data
    from expense_report
        left join fact_contracts
            on expense_report.contract_id = fact_contracts.contract_id
        left join expense_integration
            on expense_report.hourly_report_id = expense_integration.hourly_report_id
        left join integration_activity
            on
                date_trunc('day', expense_report.reported_at) = date_trunc('day', integration_activity.date)
                and fact_contracts.organization_id = integration_activity.organization_id
)

select *
from final
