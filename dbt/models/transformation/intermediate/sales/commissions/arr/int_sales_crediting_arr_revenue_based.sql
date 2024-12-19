-- int_sales_crediting_arr_revenue_based.sql
-- used for eor_benefits, entity_setup, background_checks, legal_equity, legal_consulting
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with revenue as (
    select
        organization_id,
        contract_id,
        invoice_id,
        revenue_stream_id,
        sales_revenue_date,
        revenue_in_usd,
        invoice_amount_usd,
        iff(revenue_stream_id in (111, 44, 81, 84), true, false) as is_credited_each_invoice -- used when there are crediting rules that apply to every invoice vs only the first invoice  
    from {{ ref('fact_revenues_base') }}
    where
        revenue_stream_id in (10, 111, 44, 81, 82, 84, 48, 85, 114) --removing equity_annual_subscription_fee
        and sales_revenue_date is not null
        and (revenue_in_usd > 0 or invoice_amount_usd > 0)
),

revenue_credits_working as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'r.organization_id', 'r.contract_id', 'cv.crediting_value_rule','r.revenue_stream_id', 'r.invoice_id']) }}
            as uid,
        r.organization_id,
        r.contract_id,
        cv.contract_category,
        r.revenue_stream_id,
        cv.crediting_value_rule,
        isd.time_to_pay_hours,
        iff(cv.is_payment_credit_date and not isd.is_within_payment_window and not isd.is_paid_within_x_hours, isd.money_received_at, r.sales_revenue_date) as crediting_date, -- this is to ensure we are only crediting when the money has been recieved by Deel.
        r.revenue_in_usd,
        r.invoice_amount_usd,
        case
            when r.revenue_stream_id = 10 and r.revenue_in_usd < 15 then r.revenue_in_usd --we credit up to $15 for eor_benefits
            when r.revenue_stream_id = 10 then 15
            when r.revenue_stream_id in (29, 81, 84, 85, 111) then r.revenue_in_usd / 12 -- contractor services, equity implementation fees & entity_setup
            else r.invoice_amount_usd
        end as crediting_mrr,
        row_number()
            over (partition by r.organization_id, r.contract_id, r.revenue_stream_id order by r.sales_revenue_date asc, r.revenue_in_usd desc)
            as latest_invoice_rn,
        r.is_credited_each_invoice
    from revenue as r

        left join {{ ref('crediting_value_rev_streams') }} as cv
            on r.revenue_stream_id = cv.revenue_stream_id

        left join {{ ref('int_sales_invoice_settlement') }} as isd
            on r.invoice_id = isd.invoice_id
),

final as (
    select
        uid,
        organization_id,
        contract_id,
        contract_id::string as contract_id_str, -- added to allow for deel it string contract ids and not disrupt the daily snapshot
        contract_category,
        revenue_stream_id,
        crediting_value_rule,
        crediting_date::date as crediting_date,
        sum(crediting_mrr) as crediting_mrr --aggregating here to move all entity_setup payments to one row
    from revenue_credits_working
    where
        crediting_date >= '2024-12-01'
        and (is_credited_each_invoice or latest_invoice_rn = 1) -- remove later invoices for those where we only credit the first
    group by all
)

select * from final
