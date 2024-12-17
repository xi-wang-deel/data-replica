-- int_sales_crediting_arr_contract_based.sql
-- used for contractor_services, premium and eor_mobility credits
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with contracts as (
    select *
    from {{ ref('int_sales_crediting_arr_contracts') }}
    where contract_category in ('contractor', 'eor')
),

crediting_seed as (select * from {{ ref('crediting_value_rev_streams') }}),

distinct_crediting_seed as (
    select
        revenue_stream_id,
        min(is_payment_credit_date) as is_payment_credit_date
    from crediting_seed
    group by 1
), -- needed as we have mutliple crediting value rules for one rev stream

frb as (
    select
        i.time_to_pay_hours,
        i.is_paid_within_48_hours,
        case
            when cs.is_payment_credit_date and not i.is_paid_within_48_hours then i.money_received_at
            else rb.sales_revenue_date
        end as crediting_sales_revenue_date,
        rb.*
    from {{ ref('fact_revenues_base') }} as rb

        left join {{ ref('int_sales_invoice_settlement') }} as i
            on rb.invoice_id = i.invoice_id

        left join distinct_crediting_seed as cs
            on rb.revenue_stream_id = cs.revenue_stream_id
),

revenue as (
    select
        *,
        iff(revenue_stream_id in (29), true, false) as is_credited_each_invoice, -- used when there are crediting rules that apply to every invoice vs only the first invoice 
        min(crediting_sales_revenue_date)
            over (partition by organization_id, contract_id)
            as first_payment_date,
        (sum(iff(
            revenue_stream_id = 38, revenue_in_usd, null
        ))
            over (partition by organization_id, contract_id order by crediting_sales_revenue_date)
        > 0) as is_mobility_history
    from frb
    where revenue_stream_id in ('29', '34', '38')
),

contract_credits_working as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.organization_id', 'c.contract_id', 'cv.crediting_value_rule', 'rb.invoice_id']) }} as uid,
        c.organization_id,
        c.contract_id,
        c.contract_category,
        cv.crediting_value_rule,
        rb.revenue_stream_id,
        case
            when rb.revenue_stream_id = 29 then rb.crediting_sales_revenue_date
            else rb.first_payment_date
        end as crediting_date,

        case
            when rb.revenue_stream_id = 29 then rb.revenue_in_usd / 12
            when rb.revenue_stream_id = 38 then c.mob_pricing_plan_fee
            when rb.revenue_stream_id = 34 then c.premium_pricing_plan_fee
        end as crediting_mrr,
        case
            when rb.revenue_stream_id = 38 and (c.has_mobility_management_fee_subscription or rb.is_mobility_history) then true
            when rb.revenue_stream_id = 34 and (c.ic_is_premium_active or rb.first_payment_date is not null) then true
            when rb.revenue_stream_id = 29 and rb.first_payment_date is not null then true
            else false
        end as is_included_for_credits, --logic to only pull out the rows needed for credits
        rb.is_credited_each_invoice,
        row_number() over (partition by rb.organization_id, rb.contract_id order by rb.sales_revenue_date) as latest_invoice_rn

    from contracts as c
        inner join revenue as rb
            on c.contract_id = rb.contract_id

        left join crediting_seed as cv
            on rb.revenue_stream_id = cv.revenue_stream_id

    where is_included_for_credits
),

final as (
    select
        uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        crediting_value_rule,
        crediting_date,
        crediting_mrr
    from contract_credits_working
    where
        crediting_date >= '2024-12-01'
        and (is_credited_each_invoice or latest_invoice_rn = 1) -- remove later invoices for those where we only credit the first
)

select * from final
