-- rev_payspace_deferred.sql

{{
  config(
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

date_spine as (
    select date_trunc(month, date) as month
    from {{ ref('dim_date') }}
    where
        date >= '2024-03-01'
        and date <= current_date
    group by 1
),

revenue_line_stats as (
    select *
    from {{ ref('stg_payspace_s3__revenue_line_stats') }}
),

revenue_line_details as (
    select *
    from {{ ref('stg_payspace_s3__revenue_detail_transactions') }}
    where
        is_deposit = false
        and line_item_description = 'Billing in Advance'
        and document_type != 'Credit Note'
),

parsing_dates_from_item as (
    select
        unique_key,
        financial_doc_id,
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
        financial_doc_id,
        line_item_description_manual,
        case
            when regexp_substr(start_date_str, '\\d+') is not null then
                to_date(
                    case
                        when length(regexp_substr(start_date_str, '\\d+')) = 2 then
                            concat(left(regexp_substr(start_date_str, '[A-Za-z]+'), 3), ' 01 20', regexp_substr(start_date_str, '\\d+'))
                        else
                            concat(left(regexp_substr(start_date_str, '[A-Za-z]+'), 3), ' 01 ', regexp_substr(start_date_str, '\\d+'))
                    end,
                    'mon dd yyyy'
                )
            else null
        end as start_date,
        case
            when regexp_substr(full_end_date, '\\d+') is not null then
                to_date(
                    case
                        when length(regexp_substr(full_end_date, '\\d+')) = 2 then
                            concat(left(regexp_substr(full_end_date, '[A-Za-z]+'), 3), ' 01 20', regexp_substr(full_end_date, '\\d+'))
                        else
                            concat(left(regexp_substr(full_end_date, '[A-Za-z]+'), 3), ' 01 ', regexp_substr(full_end_date, '\\d+'))
                    end,
                    'mon dd yyyy'
                )
            else null
        end as end_date
    from parsing_dates_from_item
),

enriched_invoices as (
    select
        rev.unique_key,
        rev.financial_doc_id,
        rev.payspace_entity_id,
        rev.entity_name,
        rev.billing_currency,
        rev.total_amount_local,
        rev.total_amount_w_vat_local,
        rev.transaction_date,
        s.start_date,
        s.end_date,
        datediff(month,s.start_date, s.end_date) as amortization_divisor,
        rev.total_amount_w_vat_local / amortization_divisor as monthly_amount_w_vat_local
    from revenue_line_details as rev
        left join standardizing_parsed_dates as s
            on rev.unique_key = s.unique_key
    where
        s.start_date is not null
        or s.end_date is not null
),

amortization_spine as (
    select
        ds.month,
        inv.unique_key,
        inv.financial_doc_id,
        inv.payspace_entity_id,
        inv.entity_name,
        inv.billing_currency as currency,
        inv.total_amount_local,
        inv.total_amount_w_vat_local,
        inv.transaction_date,
        inv.start_date,
        inv.end_date,
        inv.amortization_divisor,
        inv.monthly_amount_w_vat_local
    from date_spine as ds
        left join enriched_invoices as inv
            on ds.month between inv.start_date and inv.end_date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['amort.month', 'amort.unique_key']) }} as unique_key,
        amort.month,
        amort.financial_doc_id,
        amort.payspace_entity_id,
        amort.entity_name,
        amort.currency,
        amort.total_amount_local,
        amort.total_amount_w_vat_local,
        amort.transaction_date,
        amort.start_date,
        amort.end_date,
        amort.amortization_divisor,
        amort.monthly_amount_w_vat_local,
        iff(amort.currency not like 'USD%', conv.fx_rate_from_forex, 1) as fx_rate,
        round(amort.monthly_amount_w_vat_local / fx_rate, 2) as payspace_amortized_revenue_usd
    from amortization_spine as amort
        left join conversion as conv
            on
                amort.currency = conv.to_currency
                and amort.month::date = conv.conversion_date
        left join
)

select *
from final
