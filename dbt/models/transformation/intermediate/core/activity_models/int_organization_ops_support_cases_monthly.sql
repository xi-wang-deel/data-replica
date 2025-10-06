-- int_organization_ops_support_cases_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with int_support_cases_daily as (
    select *
    from {{ ref('int_organization_ops_support_cases_daily') }}
),

organization_cases_monthly_agg as (
    select
        date_trunc(month, reporting_date::date) as reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        sum(total_ops_support_cases_created) as total_ops_support_cases_created,
        sum(total_ops_support_cases_created_payroll) as total_ops_support_cases_created_payroll
    from int_support_cases_daily
    group by 1, 2, 3, 4
),

org_totals_last_12_months as (-- CTE to rank orgs cases in the last 12 months for Looker
    select
        organization_id,
        sum(total_ops_support_cases_created) as total_ops_support_cases_created_12mo,
        sum(total_ops_support_cases_created_payroll) as total_ops_support_cases_created_payroll_12mo,
        rank() over (order by sum(total_ops_support_cases_created) desc) as rank_total_cases,
        rank() over (order by sum(total_ops_support_cases_created_payroll) desc) as rank_payroll_cases
    from organization_cases_monthly_agg
    where reporting_month >= dateadd(month, -12, current_date)
    group by organization_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['agg.reporting_month', 'agg.organization_id', 'agg.business_unit', 'agg.primary_product_code']) }}
            as unique_key,
        agg.reporting_month,
        agg.organization_id,
        agg.business_unit,
        agg.primary_product_code,
        agg.total_ops_support_cases_created,
        agg.total_ops_support_cases_created_payroll,
        iff(org.rank_total_cases <= 1000, true, false) as is_top_1000_total_cases,
        iff(org.rank_payroll_cases <= 1000, true, false) as is_top_1000_payroll_cases
    from organization_cases_monthly_agg as agg
        left join org_totals_last_12_months as org
            on agg.organization_id = org.organization_id
)

select *
from final
