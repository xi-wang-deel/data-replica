-- fact_ba_benefits_off_cycle_ingests.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'benefits',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        o.off_cycle_ingests_id,
        o.contract_oid,
        o.benefit_id,

        -- Strings
        o.benefit_name,
        o.payroll_month,
        o.enrollment_status,
        o.type,
        o.status,
        o.country_code,
        o.currency,
        o.employee_selected_plan_name,
        o.employee_selected_provider_name,

        -- Numerics
        o.final_client_contribution_local,
        o.final_employee_contribution_local,
        o.final_client_contribution_usd,
        o.final_employee_contribution_usd,
        -- Booleans

        -- Dates

        -- Timestamps
        o.created_at,
        o.updated_at

        -- Semi-structured data

    from {{ ref('int_ba_benefits_off_cycle_ingests') }} as o
)

select *
from final
