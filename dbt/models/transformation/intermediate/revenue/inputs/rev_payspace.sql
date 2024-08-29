 -- rev_payspace.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue'],
    enabled = False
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
    select *
    from {{ ref('stg_payspace_s3__revenue_line_stats') }}
),

customer_stats as (
    select *
    from {{ ref('stg_payspace_s3__customer_stats') }}
),

payspace_line_item_mapping as (
    select *
    from {{ ref('payspace_line_item_mapping') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['rls.unique_key', 'cs.billing_currency']) }} as unique_key,
        rls.payspace_organization_id,
        rls.payspace_entity_id,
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
        left join sand_elijahe_transformation.dbt.payspace_line_item_mapping as plim
            on
                rls.line_item_description = plim.line_item_description
                and cs.is_managed_payspace = plim.is_outsourced_customer
    group by all
)

select *
from final
