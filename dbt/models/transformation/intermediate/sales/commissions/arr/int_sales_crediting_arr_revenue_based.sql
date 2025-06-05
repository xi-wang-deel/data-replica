-- int_sales_crediting_arr_revenue_based
-- used for eor_benefits, entity_setup, background_checks, legal_equity, legal_consulting
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with revenue as (
    select
        r.organization_id,
        r.contract_id,
        r.invoice_id,
        r.revenue_stream_id::int as revenue_stream_id,
        case -- eor_benefits need to be split into the underlying 3 types
            when r.revenue_stream_id = 10 then r.revenue_stream_type
        end as revenue_stream_type_adjusted,
        r.sales_revenue_date,
        r.revenue_in_usd,
        iff(r.revenue_stream_id in (111, 44, 81, 84), true, false) as is_credited_each_invoice, -- used when there are crediting rules that apply to every invoice vs only the first invoice

        cv.comparison_revenue_stream_id::int as comparison_revenue_stream_id,
        cv.contract_category,
        cv.is_payment_credit_date,
        coalesce(revenue_stream_type_adjusted, cv.crediting_value_rule) as crediting_value_rule_adjusted,

        -- boolean flags per eor contract to track whether the benefit is mandatory or not, default is not mandatory
        e.is_healthcare_benefit_mandatory,
        e.is_life_benefit_mandatory,
        e.is_pension_benefit_mandatory,
        e.is_meal_voucher_benefit_mandatory,
        e.is_mental_health_benefit_mandatory,
        e.is_fertility_benefit_mandatory

    from {{ ref('fact_revenues_base') }} as r

        left join {{ ref('crediting_value_rev_streams') }} as cv
            on r.revenue_stream_id = cv.revenue_stream_id

        left join {{ ref('int_eor_contracts') }} as e
            on r.contract_id = e.contract_id

    where
        r.revenue_stream_id in (10, 111, 44, 67, 71, 81, 82, 84, 48, 85, 114, 132, 140, 141, 144) --removing equity_annual_subscription_fee
        and r.sales_revenue_date is not null
        and r.revenue_in_usd > 0
),

revenue_credits_working as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'r.organization_id', 'r.contract_id', 'r.crediting_value_rule_adjusted', 'r.revenue_stream_id', 'r.invoice_id']) }}
            as uid,
        r.organization_id,
        r.contract_id,
        r.contract_category,
        r.revenue_stream_id,
        r.revenue_stream_type_adjusted as revenue_stream_type,
        r.crediting_value_rule_adjusted as crediting_value_rule,
        isd.time_to_pay_hours,
        iff(r.is_payment_credit_date and not isd.is_within_payment_window and not isd.is_paid_within_x_hours, isd.money_received_at, r.sales_revenue_date) as crediting_date, -- this is to ensure we are only crediting when the money has been recieved by Deel.
        r.revenue_in_usd,

        -- credit up to $15 for each type in eor_benefits, eor_meal_voucher, eor_mental_health, and eor_fertility_fee, but only if it is not mandatory
        case
            -- revenue_stream_id=10 needs to be split
            when r.revenue_stream_type_adjusted = 'eor_health_fee'
                then r.is_healthcare_benefit_mandatory
            when r.revenue_stream_type_adjusted = 'eor_life_insurance_fee'
                then r.is_life_benefit_mandatory
            when r.revenue_stream_type_adjusted = 'eor_pension_fee'
                then r.is_pension_benefit_mandatory
            when r.revenue_stream_id = 132
                then r.is_meal_voucher_benefit_mandatory
            when r.revenue_stream_id = 140
                then r.is_mental_health_benefit_mandatory
            when r.revenue_stream_id = 141
                then r.is_fertility_benefit_mandatory
            else false -- default is not mandatory
        end as is_benefit_mandatory,

        -- setting crediting_mrr
        case
            when r.revenue_stream_id in (10, 132, 140, 141)
                then iff(is_benefit_mandatory = true, 0, least_ignore_nulls(r.revenue_in_usd, 15))
            -- travel insurance monthly is capped at $39, and the annual plans adjusted to $39
            when r.revenue_stream_id = 67 then least_ignore_nulls(r.revenue_in_usd, 39)
            when r.revenue_stream_id = 71 then 39
            -- contractor services, equity implementation fees & entity_setup
            when r.revenue_stream_id in (29, 81, 84, 85, 111, 144) then r.revenue_in_usd / 12
            else r.revenue_in_usd
        end as crediting_mrr,
        row_number()
            over (
                partition by r.organization_id, r.contract_id, r.comparison_revenue_stream_id, r.crediting_value_rule_adjusted
                order by r.sales_revenue_date asc, r.revenue_in_usd desc, r.invoice_id asc
            )
            as latest_invoice_rn,
        r.is_credited_each_invoice
    from revenue as r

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
