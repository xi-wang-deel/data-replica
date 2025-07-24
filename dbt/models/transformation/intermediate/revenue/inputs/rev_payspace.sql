-- rev_payspace.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily', 'revenue']
) }}
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

revenue_line_stats as (
    select
        *,
        case
            when
                transaction_month >= '2025-06-01'
                and substr(to_varchar(payspace_organization_id), 1, 2) in ('10', '20')
                then substr(to_varchar(payspace_organization_id), 3)
            else to_varchar(payspace_organization_id)
        end as no_prefix_payspace_organization_id
    from {{ ref('stg_payspace_s3__revenue_line_stats') }}
    where
        line_item_description != 'Billing in Advance'
),

customer_stats as (
    select *
    from {{ ref('stg_payspace_s3__customer_stats') }}
),

payspace_line_item_mapping as (
    select *
    from {{ ref('payspace_line_item_mapping') }}
),

payspace_revenue_adjustments as (
    select
        {{ dbt_utils.generate_surrogate_key(['adj.month', 'adj.currency', 'adj.line_item_description']) }} as unique_key,
        null as payspace_organization_id,
        null as no_prefix_payspace_organization_id,
        null as organization_id, --we don't have in 2024 the revenues at org_level
        null as payspace_entity_id,
        null as payspace_entity_name,
        plim.deel_revenue_stream_id as revenue_stream_id,
        adj.line_item_description,
        null as revenue_type,
        adj.amount_local::float as amount_local,
        null as is_managed_payspace,
        adj.month::date as revenue_month,
        adj.currency,
        iff(adj.currency not like 'USD%', conv.fx_rate_from_forex, 1) as fx_rate,
        round(adj.amount_local::float / fx_rate, 2) as revenue_usd
    from {{ ref('payspace_revenue_adjustments_log_2024') }} as adj
        left join conversion as conv
            on
                adj.currency = conv.to_currency
                and adj.month::date = conv.conversion_date
        left join payspace_line_item_mapping as plim
            on
                adj.line_item_description = plim.line_item_description
                and plim.is_outsourced_customer = false


),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['rls.unique_key', 'cs.billing_currency']) }} as unique_key,
        rls.payspace_organization_id,
        rls.no_prefix_payspace_organization_id,
        rls.payspace_entity_id,
        rls.payspace_entity_name,
        mod(abs(hash(rls.no_prefix_payspace_organization_id)), 1000000) + 1000000 as organization_id,
        --range between 1M-2M
        plim.deel_revenue_stream_id as revenue_stream_id,
        rls.line_item_description,
        rls.revenue_type,
        rls.amount_local,
        cs.is_managed_payspace,
        rls.transaction_month as revenue_month,
        cs.billing_currency as currency,
        iff(currency not like 'USD%', conv.fx_rate_from_forex, 1) as fx_rate,
        round(rls.amount_local / fx_rate, 2) as revenue_usd
    from revenue_line_stats as rls
        left join customer_stats as cs
            on
                rls.payspace_entity_id = cs.payspace_entity_id
                and rls.transaction_month = cs.transaction_month
                and rls.revenue_type = cs.revenue_type
        left join conversion as conv
            on
                currency = conv.to_currency
                and cs.transaction_month::date = conv.conversion_date
        left join payspace_line_item_mapping as plim
            on
                rls.line_item_description = plim.line_item_description
                and coalesce(cs.is_managed_payspace, false) = plim.is_outsourced_customer

    group by all

    union all

    select *
    from payspace_revenue_adjustments
)

select *
from final
where revenue_stream_id is not null
