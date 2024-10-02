--int_ic_fixed_revenue_landing.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily', 'revenue'],
    enabled = false
)
}}

with price as (
    select
        pa.team_id,
        p.pricing_plan_fee
    --pricing structure from ic is applied at team_id level
    from {{ ref('stg_deel_public__pricing_applied') }} as pa
        left join {{ ref('stg_deel_public__pricing') }} as p
            on pa.pricing_id = p.pricing_id
),

contracts as (
    select
        contract_oid,
        contract_id,
        team_id,
        date_trunc('month', effective_date) as effective_month,
        date_trunc('month', coalesce(actual_end_date, '2030-01-01')) as completed_month,
        contract_type
    from {{ ref('int_contracts') }}
    where contract_type = 'ongoing_time_based'
),

period as (
    select distinct date_trunc('month', date) as month from {{ ref('int_date') }}
),

periods_charges as (
    select distinct
        period.month,
        c.contract_id,
        pr.pricing_plan_fee
    --connecting the date spine with price and contracts to have the expected charges
    from
        period
        left join
            contracts as c
            on date_trunc('month', period.month) between c.effective_month and c.completed_month
        left join
            price as pr
            on c.team_id = pr.team_id
),

saas_invoices as (
    select
        i.invoice_id,
        date_trunc('month', i.issued_at) as issued_month,
        dateadd('month', 1, issued_month) as next_issued_month,
        c.contract_id,
        i.organization_id,
        i.amount_usd
    --getting all saas fees invoices from fixed ic contracts
    from {{ ref('base_invoices') }} as i
        left join contracts as c
            on split_part(i.description, 'for contract ', 2) = c.contract_oid
    where
        i.contract_id in (-207, -208)
        and i.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and c.contract_type = 'ongoing_time_based'
),

contractor_revenue as (
    select
        date_trunc('month', r.revenue_date) as revenue_month,
        dateadd('month', 1, revenue_month) as next_revenue_month,
        contract_id,
        organization_id,
        r.revenue_in_usd as total_revenue_usd
    --getting all saas fee revenues
    from
        {{ ref('fact_revenues_base') }} as r
    where
        revenue_stream_id = 28
),

final as (
    select
        p.month,
        fr.contract_id,
        fr.organization_id,
        p.pricing_plan_fee,
        --we use the payment rate to preview how much of the amount issued will convert to revenue
        div0null(sum(fr.total_revenue_usd), sum(i.amount_usd)) as payment_rate

    from
        periods_charges as p
        left join saas_invoices as i
            on
                p.month = i.next_issued_month
                and p.contract_id = i.contract_id
        left join contractor_revenue as fr
            on
                p.month = fr.next_revenue_month
                and p.contract_id = fr.contract_id

    where date_trunc('year', p.month) <= date_trunc('year', current_date())
    group by all
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['month', 'contract_id', 'organization_id']) }} as unique_key
from final
