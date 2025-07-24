-- rev_payspace_deferred.sql

{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily', 'revenue'],
) }}


with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

payspace_line_item_mapping as (
    select *
    from {{ ref('payspace_line_item_mapping') }}
),

date_spine as (
    select date_trunc(month, date) as month
    from {{ ref('int_date') }}
    where
        date >= '2024-03-01'
        and date <= current_date
    group by 1
),

historical_amortized_revenue as (
    select
        r.month::date as month,
        {{ dbt_utils.generate_surrogate_key(['r.month', 'r.currency', 'r.line_item_description']) }} as unique_key,
        null as payspace_entity_id,
        r.currency,
        rs.revenue_stream_id,
        r.line_item_description,
        null as payspace_organization_id,
        null as payspace_entity_name,
        null as no_prefix_payspace_organization_id,
        null as organization_id,
        null as amount_local,
        null as transaction_month,
        null as start_date,
        null as end_date,
        null as amortization_divisor,
        r.amount_local::float as monthly_amount_local
    from {{ ref('payspace_historical_amortized_revenue') }} as r
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on r.line_item_description = rs.revenue_stream
),

customer_stats as (
    select *
    from {{ ref('stg_payspace_s3__customer_stats') }}
),

revenue_line_details as (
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
        is_deposit = false
        and line_item_description = 'Billing in Advance'
        and transaction_month >= '2024-08-01' -- We only amortize invoices issued on or after August 1 2024. We receive pre-amortized values from Payspace for invoices prior.
),

parsing_dates_from_item as (
    select
        unique_key,
        line_item_description_manual,
        regexp_substr(line_item_description_manual, '([A-Za-z]+\'?\\s*\\d{2,4})\\s*[-–]\\s*([A-Za-z]+\'?\\s*\\d{2,4})') as date_range,
        regexp_substr(line_item_description_manual, '([A-Za-z]+)\\s*\\d{4}\\s*to\\s*([A-Za-z]+)\\s*\\d{4}') as date_range_to,
        regexp_substr(line_item_description_manual, '([A-Za-z]+)\\s*\'\\d{2}\\s*[-–]\\s*([A-Za-z]+)\\s*\'\\d{2}') as date_range_apostrophe,
        split_part(coalesce(
            regexp_substr(line_item_description_manual, '([A-Za-z]+\'?\\s*\\d{2,4})\\s*[-–]\\s*([A-Za-z]+\'?\\s*\\d{2,4})'),
            regexp_substr(line_item_description_manual, '([A-Za-z]+)\\s*\\d{4}\\s*to\\s*([A-Za-z]+)\\s*\\d{4}'),
            regexp_substr(line_item_description_manual, '([A-Za-z]+)\\s*\'\\d{2}\\s*[-–]\\s*([A-Za-z]+)\\s*\'\\d{2}')
        ), '-', 1) as start_date_str,
        split_part(coalesce(
            regexp_substr(line_item_description_manual, '([A-Za-z]+\'?\\s*\\d{2,4})\\s*[-–]\\s*([A-Za-z]+\'?\\s*\\d{2,4})'),
            regexp_substr(line_item_description_manual, '([A-Za-z]+)\\s*\\d{4}\\s*to\\s*([A-Za-z]+)\\s*\\d{4}'),
            regexp_substr(line_item_description_manual, '([A-Za-z]+)\\s*\'\\d{2}\\s*[-–]\\s*([A-Za-z]+)\\s*\'\\d{2}')
        ), '-', 2) as end_date_str,
        case
            when contains(start_date_str, '–') then split_part(start_date_str, '–', 2)
            else end_date_str
        end as full_end_date
    from revenue_line_details
),

standardizing_parsed_dates as (
    select
        unique_key,
        line_item_description_manual,
        case
            when regexp_substr(start_date_str, '\\d+') is not null
                then
                    try_to_date(
                        case
                            when length(regexp_substr(start_date_str, '\\d+')) = 2
                                then
                                    concat(left(regexp_substr(start_date_str, '[A-Za-z]+'), 3), ' 01 20', regexp_substr(start_date_str, '\\d+'))
                            else
                                concat(left(regexp_substr(start_date_str, '[A-Za-z]+'), 3), ' 01 ', regexp_substr(start_date_str, '\\d+'))
                        end,
                        'mon dd yyyy'
                    )
        end as start_date,
        case
            when regexp_substr(full_end_date, '\\d+') is not null
                then
                    to_date(
                        case
                            when length(regexp_substr(full_end_date, '\\d+')) = 2
                                then
                                    concat(left(regexp_substr(full_end_date, '[A-Za-z]+'), 3), ' 01 20', regexp_substr(full_end_date, '\\d+'))
                            else
                                concat(left(regexp_substr(full_end_date, '[A-Za-z]+'), 3), ' 01 ', regexp_substr(full_end_date, '\\d+'))
                        end,
                        'mon dd yyyy'
                    )
        end as end_date
    from parsing_dates_from_item
),

enriched_invoices as (
    select
        rev.unique_key,
        rev.payspace_entity_id,
        rev.amount_local,
        rev.transaction_month,
        rev.payspace_organization_id,
        rev.payspace_entity_name,
        rev.no_prefix_payspace_organization_id,
        mod(abs(hash(rev.no_prefix_payspace_organization_id)), 1000000) + 1000000 as organization_id,
        cs.billing_currency as currency,
        plim.deel_revenue_stream_id as revenue_stream_id,
        rev.line_item_description,
        s.start_date,
        s.end_date,
        datediff(month, s.start_date, s.end_date) as amortization_divisor,
        nullifzero(rev.amount_local) / nullifzero(amortization_divisor) as monthly_amount_local
    from revenue_line_details as rev
        left join standardizing_parsed_dates as s
            on rev.unique_key = s.unique_key
        left join customer_stats as cs
            on
                rev.payspace_entity_id = cs.payspace_entity_id
                and rev.transaction_month = cs.transaction_month
                and rev.revenue_type = cs.revenue_type
        left join payspace_line_item_mapping as plim
            on
                rev.line_item_description = plim.line_item_description
                and cs.is_managed_payspace = plim.is_outsourced_customer
    where
        s.start_date is not null
        or s.end_date is not null
),

amortization_spine as (
    select
        ds.month,
        inv.unique_key,
        inv.payspace_entity_id,
        inv.currency,
        inv.revenue_stream_id,
        inv.line_item_description,
        inv.payspace_organization_id,
        inv.payspace_entity_name,
        inv.no_prefix_payspace_organization_id,
        inv.organization_id,
        inv.amount_local,
        inv.transaction_month,
        inv.start_date,
        inv.end_date,
        inv.amortization_divisor,
        inv.monthly_amount_local
    from date_spine as ds
        left join enriched_invoices as inv
            on ds.month between inv.start_date and inv.end_date
),

combine_historicals as (
    select *
    from amortization_spine

    union all

    select *
    from historical_amortized_revenue
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hist.month', 'hist.unique_key']) }} as unique_key,
        hist.month,
        hist.payspace_entity_id,
        hist.revenue_stream_id,
        hist.line_item_description,
        hist.payspace_organization_id,
        hist.payspace_entity_name,
        hist.no_prefix_payspace_organization_id,
        hist.organization_id,
        hist.amount_local,
        hist.transaction_month,
        hist.start_date,
        hist.end_date,
        hist.amortization_divisor,
        hist.monthly_amount_local,
        hist.currency,
        iff(hist.currency not like 'USD%', conv.fx_rate_from_forex, 1) as fx_rate,
        round(nullifzero(hist.monthly_amount_local) / nullifzero(fx_rate), 2) as revenue_usd
    from combine_historicals as hist
        left join conversion as conv
            on
                hist.currency = conv.to_currency
                and hist.month::date = conv.conversion_date
)

select *
from final
