{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with health_fee_revenue as (
    select
        contract_id,
        'health_fee_revenue' as revenue_type,
        date_trunc('month', invoice_issued_at) as date_month,
        sum(health_fee_usd) as revenue_usd,
        0 as premium_usd
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    group by 1, 2, 3, 5
),

health_fee_revenue_sr as (
    select
        contract_id,
        'health_fee_revenue' as revenue_type,
        date_trunc('month', invoice_issued_at) as date_month,
        sum(health_fee_usd) as revenue_usd,
        0 as premium_usd
    from {{ ref('rev_eor_benefit_service_reports') }}
    group by 1, 2, 3, 5
),

pension_fee_revenue as (
    select
        contract_id,
        'pension_fee_revenue' as revenue_type,
        date_trunc('month', invoice_issued_at) as date_month,
        sum(pension_fee_usd) as revenue_usd,
        0 as premium_usd
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    group by 1, 2, 3, 5
),

pension_fee_revenue_sr as (
    select
        contract_id,
        'pension_fee_revenue' as revenue_type,
        date_trunc('month', invoice_issued_at) as date_month,
        sum(pension_fee_usd) as revenue_usd,
        0 as premium_usd
    from {{ ref('rev_eor_benefit_service_reports') }}
    group by 1, 2, 3, 5
),

premium_share_revenue as (
    select
        contract_id,
        'premium_share_revenue' as revenue_type,
        date_trunc('month', event_timestamp) as date_month,
        sum(revenue_premium_share_usd) as revenue_usd,
        sum(premium_paid_usd) as premium_usd
    from {{ ref('base_eor_healthcare_events') }}
    where event_type in ('first_enrolment', 'ongoing_enrolment', 'change_of_enrolment')
    group by 1, 2, 3
),

merged as (
    select *
    from health_fee_revenue

    union all

    select *
    from health_fee_revenue_sr

    union all

    select *
    from pension_fee_revenue

    union all

    select *
    from pension_fee_revenue_sr

    union all

    select *
    from premium_share_revenue
)

select
    contract_id,
    date_month,
    sum(case when revenue_type = 'health_fee_revenue' then revenue_usd end) as health_fee_usd,
    sum(case when revenue_type = 'pension_fee_revenue' then revenue_usd end) as pension_fee_usd,
    sum(case when revenue_type = 'premium_share_revenue' then revenue_usd end) as revenue_premium_share_usd,
    sum(case when revenue_type = 'premium_share_revenue' then premium_usd end) as premium_usd,
    sum(revenue_usd) as total_benefits_revenue_usd
from merged
group by 1, 2
