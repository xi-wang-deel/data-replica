-- int_organization_ops_support_cases_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with support_cases_daily as ( -- to be replaced with support cases activity model in the future
    select
        * exclude organization_id,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id
    from {{ ref('int_zendesk_support_deel__support_cases') }}
    where created_at between '2023-06-14' and dateadd(day, -1, current_date()) -- to match date range of int_daily_activity

),

cases_metrics_daily as ( -- group by day and create Ops Cases KPI
    select
        {{ dbt_utils.generate_surrogate_key(['created_at', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        created_at as reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        count(distinct root_ticket_id) as total_ops_support_cases_created,
        count(case when last_group_category = 'Payroll' then 1 end) as total_ops_support_cases_created_payroll

    from support_cases_daily
    where is_outbound = false
    group by all
)

select *
from cases_metrics_daily
