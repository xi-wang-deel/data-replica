-- rpt_credit_consumption.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with parent_superseding_reference as (
    select * from {{ ref('rpt_parent_superseding_reference') }}
),

prepaid_billing_client_contracts as (
    -- prepaid billing contracts modified end date
    select
        * exclude (end_date),
        case
            -- admin auto-sync has 1 day adjustment
            when creation_method = 'AUTOMATICALLY' then end_date::date - interval '1 day'
            -- same month and day but different year --> likely inputted incorrectly
            when month(start_date) = month(end_date) and day(start_date) = day(end_date) then end_date::date - interval '1 day'
            else end_date::date
        end as end_date,
        end_date as end_date_original
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
    where status != 'CANCELLED'
),

prepaid_billing_periods as (
    select * from {{ ref('stg_deel_public__prepaid_billing_periods') }}
),

fee_balance_transactions_with_invoice_type as (
    -- simplify transactions to invoice and type grain
    select
        organization_id,
        invoice_id,
        type,
        sum(amount) as amount,
        min(created_at) as created_at
    from {{ ref('stg_deel_public__fee_balance_transactions') }}
    where canceled_at is null
    group by all
),

fee_balance_transactions as (
    -- simplify transactions to invoice grain
    select
        organization_id,
        invoice_id,
        sum(amount) as amount,
        min(created_at) as created_at
    from fee_balance_transactions_with_invoice_type
    group by all
),

salesforce_opportunity_line_items_years as (
    -- checking salesforce line_items for the start and end date of the year
    -- this is what the customer sees as year 1/2/3/etc.
    -- sometimes not aligned with contract start and end date because of reasons like coterms
    select
        li.opportunity_id,
        o.quote_id is not null as has_quote,
        o.order_form_start_date,
        o.order_form_end_date,
        regexp_substr(li.order_form_year, 'Year (\\d)', 1, 1, 'e', 1) as order_form_year,
        min(li.order_form_start_date) as min_year_start_date,
        max(li.order_form_end_date) as agg_max_year_end_date,
        case -- modify end date if it is >= 24 months (clearly wrong)
            when
                datediff(month, min_year_start_date, agg_max_year_end_date + interval '1 month') >= 24
                then min_year_start_date + interval '1 year' - interval '1 day'
            else agg_max_year_end_date
        end as max_year_end_date

    from {{ ref('stg_salesforce_deel__opportunity_line_items') }} as li
        left join {{ ref('stg_salesforce_deel__opportunities') }} as o
            on li.opportunity_id = o.opportunity_id
    where order_form_year rlike 'Year \\d.*'
    group by all
),

opportunity_year_dates as (
    -- modified start and end dates for each year of the order form
    -- adjusted for bad data
    select
        opportunity_id,
        has_quote,
        order_form_start_date,
        order_form_end_date,
        max(order_form_year) over (partition by opportunity_id) as opportunity_length_years,
        order_form_year,
        min_year_start_date,
        max_year_end_date,

        lag(max_year_end_date, 1, null) over (partition by opportunity_id order by order_form_year asc) as prev_max_year_end_date,

        case -- start date of current year can't be less than the end year of the previous
            when min_year_start_date < prev_max_year_end_date then prev_max_year_end_date + interval '1 day'
            else coalesce(min_year_start_date, order_form_start_date)
        end as order_form_year_start_date,

        case -- if end date is less than start date (for whatever reason), just add 1 year to start date.
            when max_year_end_date <= order_form_year_start_date then order_form_year_start_date + interval '1 year' - interval '1 day'
            else coalesce(max_year_end_date, order_form_end_date)
        end as order_form_year_end_date

    from salesforce_opportunity_line_items_years
),

contract_installments as (
    --
    select
        {{ dbt_utils.generate_surrogate_key(['cc.prepaid_billing_client_contract_id', 'bp.invoice_id']) }} as temp_unique_key,

        -- contract
        cc.organization_id,
        cc.prepaid_billing_client_contract_id,
        cc.sync_reference as opportunity_id,
        cc_original.prepaid_billing_client_contract_id as original_prepaid_billing_client_contract_id,
        bp.prepaid_billing_period_id as period_id,
        cc.status as contract_status,

        cc_original.billing_frequency,
        case
            when cc_original.billing_frequency = 'MONTHLY' then 12
            when cc_original.billing_frequency = 'QUARTERLY' then 4
            when cc_original.billing_frequency = 'SEMIANNUALLY' then 2
            when cc_original.billing_frequency = 'ANNUALLY' then 1
        end as invoices_per_installment_year,

        cc.start_date::date as admin_contract_start_date, -- the superseding order form
        cc.end_date::date as admin_contract_end_date, -- the superseding order form


        -- rollover
        cc.has_credit_rollover,
        cc.credit_rollover_percent / 100 as credit_rollover_percent,


        -- CALCULATE FALL BACK INSTALLMENT YEAR
        -- billing period number based on the order of the invoice in the original contract
        -- later, we use the parent_superseding_contract's dates for to determine the valid_from and valid_to dates
        -- for contracts superseded contracts, this is more generous than assuming installment_year = 1
        dense_rank() over (partition by original_prepaid_billing_client_contract_id order by bp.start_date) as period,
        case -- year of the installment
            when invoices_per_installment_year is not null then floor((period - 1) / invoices_per_installment_year) + 1
            when datediff('month', cc_original.start_date::date, bp.start_date::date) <= 0 then 1 -- fallback compares the billing period date to the original contract's date
            else floor(datediff('month', cc_original.start_date::date, bp.start_date::date) / 12 + 1)
        end as installment_year_calculation,

        greatest(
            ceil(datediff('month', admin_contract_start_date, admin_contract_end_date + interval '1 day') / 12),
            1
        ) as admin_contract_length_years, -- minimum length 1

        least(installment_year_calculation, admin_contract_length_years) as fallback_installment_year, -- year can't be greater than contract length

        dateadd('year', installment_year_calculation - 1, admin_contract_start_date) as fallback_credit_valid_from,
        least(admin_contract_end_date, dateadd('day', -1, dateadd('year', installment_year_calculation, admin_contract_start_date)))
            as fallback_credit_valid_to,

        -- invoices
        bp.invoice_id,
        bp.start_date::date as billing_period_start_date,
        bp.end_date::date as billing_period_end_date,
        fi.status as invoice_status,
        fi.issued_at as invoice_issued_at,
        fi.paid_at as invoice_paid_at,


        cc.prepaid_amount_total,
        coalesce(bp.amount, fi.amount_usd) as period_amount, -- not used
        bt.amount as balance_transaction_amount -- actual increase in prepaid billing credits

    from prepaid_billing_client_contracts as cc_original
        left join prepaid_billing_periods as bp
            on cc_original.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
        left join {{ ref('int_child_invoices') }} as fi
            on bp.invoice_id = fi.invoice_id
        left join fee_balance_transactions as bt
            on bp.invoice_id = bt.invoice_id

        -- superseding
        left join parent_superseding_reference as superseding
            on cc_original.sync_reference = superseding.child
        left join prepaid_billing_client_contracts as cc -- take details from parent superseding order form
            on
                cc.prepaid_billing_client_contract_id
                = coalesce(superseding.parent_prepaid_billing_client_contract_id, cc_original.prepaid_billing_client_contract_id)
),

credit_valid_windows as (
    -- final determination for the credit valid_from and valid_to
    -- first use based on parent superseding billing periods
    -- fallback uses original
    select
        i.*,

        o.opportunity_length_years,
        coalesce(o.opportunity_length_years, i.admin_contract_length_years) as order_form_length_years,

        coalesce(o.order_form_year_start_date, i.fallback_credit_valid_from) as credit_valid_from,
        coalesce(o.order_form_year_end_date, i.fallback_credit_valid_to) as credit_valid_to,
        coalesce(o.order_form_year, i.fallback_installment_year)::int as order_form_year

    from contract_installments as i
        left join opportunity_year_dates as o
            on
                i.opportunity_id = o.opportunity_id
                and (
                    (i.fallback_installment_year = o.order_form_year) -- join the same installment year
                    or
                    (o.order_form_year = 1) -- default always join year 1
                )

    -- opportunity_year_dates can be overlapping, so select the maximum installment_year
    qualify 1 = row_number() over (partition by i.temp_unique_key order by o.order_form_year desc)
),


credit_windows as (
    -- aggregate windows to credit_valid_to dates only
    select
        ci.organization_id,
        ci.credit_valid_to,
        boolor_agg(coalesce(has_credit_rollover, false)) as has_credit_rollover,
        max(coalesce(credit_rollover_percent, 0)) as credit_rollover_percent,
        sum(ci.period_amount) as total_amount, -- theoretical funding of DBCs from billing period
        coalesce(sum(ci.balance_transaction_amount), 0) as balance_amount, -- actual funding of DBCs based on change in fee balance transactions from paying prepaid billing invoices
        sum(balance_amount) over (partition by ci.organization_id order by ci.credit_valid_to) as consumption_threshold -- up to and including credit_valid_to, what is the cumulative expected consumption
    from credit_valid_windows as ci
    group by all
),

calc_consumption as (
    -- add consumption
    select
        {{ dbt_utils.generate_surrogate_key(['cw.organization_id', 'cw.credit_valid_to']) }} as unique_key,
        cw.organization_id,
        cw.credit_valid_to as prepaid_credit_valid_to,

        coalesce(cw.balance_amount, 0) as paid_prepaid_credits_in_period,
        coalesce(-sum(bt.amount), 0) as fee_consumption_to_date,
        fee_consumption_to_date
        - lag(fee_consumption_to_date, 1, 0) over (partition by cw.organization_id order by cw.credit_valid_to) as fee_consumption_in_period,

        cw.consumption_threshold,
        cw.consumption_threshold - fee_consumption_to_date as consumption_delta,

        boolor_agg(cw.has_credit_rollover) as has_credit_rollover,
        max(cw.credit_rollover_percent) as credit_rollover_percent

    from credit_windows as cw
        left join fee_balance_transactions_with_invoice_type as bt
            on
                cw.credit_valid_to::date >= bt.created_at::date
                and cw.organization_id = bt.organization_id
                and bt.type in ('PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_REFUND', 'DEEL_CREDIT_SPENDING')
                and bt.amount < 0
    group by all
),

calc_credit_rollover as (
    select
        *,

        case
            when
                has_credit_rollover
                then paid_prepaid_credits_in_period * credit_rollover_percent
            else 0
        end as max_credit_rollover_amount,

        case
            when consumption_delta > 0 then least(max_credit_rollover_amount, consumption_delta)
            else 0
        end as elected_to_rollover,

        sum(elected_to_rollover)
            over (partition by organization_id order by prepaid_credit_valid_to)
            as elected_to_rollover_to_date,

        row_number() over (partition by organization_id order by prepaid_credit_valid_to) as expiry_order_number

    from calc_consumption
)

select *
from calc_credit_rollover
