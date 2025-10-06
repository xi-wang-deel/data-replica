-- rpt_historical_gp_key_metrics.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy = 'merge',
    unique_key = 'month',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll'
) }}


with active_gp_contracts as (
    select
        date_trunc('month', a.activity_date) as month,
        count(
            distinct case
                when
                    e.has_embedded_payroll_enabled = false
                    and e.is_soft_gp_enabled = false
                    then a.contract_oid
            end
        ) as monthly_active_gp_contracts
    from {{ ref('fact_gp_employments_activity') }} as a
        left join {{ ref('dim_gp_entities') }} as e
            on a.payroll_legal_entity_id = e.payroll_legal_entity_id
        left join {{ ref('dim_organization') }} as o
            on e.organization_id = o.organization_id
    where a.activity_date >= '2023-06-01'
    group by 1
),

active_gp_entities as (
    select
        date_trunc('month', date) as month,
        count(distinct payroll_legal_entity_id) as monthly_active_gp_entities
    from {{ ref('fact_payroll_entities_activity') }}
    where
        date >= '2023-06-01'
        and has_embedded_payroll_enabled = false
        and is_soft_gp_enabled = false
        and experience_type = 'GP'
    group by 1
),

active_gp_clients as (
    select
        date_trunc('month', ea.date) as month,
        count(distinct le.organization_id) as monthly_active_gp_clients
    from {{ ref('fact_payroll_entities_activity') }} as ea
        left join {{ ref('dim_legal_entity') }} as le
            on ea.payroll_legal_entity_id = le.legal_entity_id
    where
        ea.date >= '2023-06-01'
        and ea.experience_type = 'GP'
        and ea.is_soft_gp_enabled = false
        and ea.has_embedded_payroll_enabled = false
    group by 1
),

revenue as (
    select
        date_trunc('month', r.revenue_date) as month,
        sum(r.revenue_in_usd) as monthly_gp_revenue_usd
    from {{ ref('fact_revenues') }} as r
        left join {{ ref('dim_revenue_stream') }} as s
            on r.revenue_stream_id = s.revenue_stream_id
    where
        r.revenue_date >= '2023-06-01'
        and s.revenue_category = 'Global payroll'
    group by 1
),

onboarding as (
    select
        date_trunc('month', first_payroll_cycle_generated_at) as month,
        avg(time_to_onboard_client_days) as monthly_avg_days_to_onboard,
        median(time_to_onboard_client_days) as monthly_median_days_to_onboard
    from {{ ref('fact_gp_organization') }}
    where
        time_to_onboard_client_days > 0
        and first_payroll_cycle_generated_at >= '2023-06-01'
    group by 1
),

final as (
    select
        active_gp_contracts.month,
        active_gp_contracts.monthly_active_gp_contracts,
        active_gp_entities.monthly_active_gp_entities,
        active_gp_clients.monthly_active_gp_clients,
        revenue.monthly_gp_revenue_usd,
        onboarding.monthly_avg_days_to_onboard,
        onboarding.monthly_median_days_to_onboard
    from active_gp_contracts
        left join active_gp_entities
            on active_gp_contracts.month = active_gp_entities.month
        left join active_gp_clients
            on active_gp_contracts.month = active_gp_clients.month
        left join revenue
            on active_gp_contracts.month = revenue.month
        left join onboarding
            on active_gp_contracts.month = onboarding.month
)

select f.*
from final as f
{% if is_incremental() %}
where f.month >= (select max(this.month) from {{ this }} as this)
{% endif %}
