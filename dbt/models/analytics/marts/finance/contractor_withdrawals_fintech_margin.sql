-- contractor_withdrawals_fintech_margin.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with withdrawals_revenues as (
    select
        transaction_id,
        sum(iff(revenue_stream_id = 25, revenue_local_currency, 0)) as provider_fixed_revenue,
        sum(iff(revenue_stream_id = 25, revenue_usd, 0)) as provider_fixed_revenue_usd,
        sum(iff(revenue_stream_id = 26, revenue_local_currency, 0)) as provider_variable_revenue,
        sum(iff(revenue_stream_id = 26, revenue_usd, 0)) as provider_variable_revenue_usd,
        sum(revenue_local_currency) as revenue_in_local_currency,
        sum(revenue_usd) as revenue_in_usd
    from
        {{ ref('transactional_revenue') }}
    where
        revenue_category = 'Fintech withdrawal'
    group by
        transaction_id
),

cte_to_flag_deel_contractors as (
    select
        contractor_profile_id,
        boolor_agg(organization_id in (3536, 72564, 5650, 3940, 17757, 39203)) as is_internal_deel_contractor

    from
        {{ ref('fact_contracts') }}  -- to be referenced to transformation when fact_contracts is refactored
    group by 1
),

tms_base_table as (
    select
        t.financial_transaction_id,
        t.provider,
        t.created_at,
        t.provider_rate,
        t.provider_fx_rate,
        t.amount,
        t.currency,
        t.usd_amount,
        t.market_fx_rate,
        t.fee,
        t.provider_tax_fee,
        t.provider_tax_fee_currency,
        t.provider_official_fx_rate,
        acc.financial_account_id,
        reconc.attachment_currency,
        reconc.attachment_amount,
        reconc.type,
        reconc.is_reconciled,
        reconc.attachment_counter_party_currency,
        reconc.attachment_counter_party_amount,
        reconc.deel_platform_id

    from
        {{ ref('fact_treasury_transactions') }} as t -- to be referenced to transformation when treasury is refactored
        left join {{ ref('dim_treasury_account') }} as acc -- to be referenced to transformation when treasury is refactored
            on acc.financial_account_id = t.financial_account_id
        left join {{ ref('fact_treasury_reconciliations') }} as reconc -- to be referenced to transformation when treasury is refactored
            on reconc.reconciliation_id = t.reconciliation_id
            and reconc.deel_platform_type = 'Withdrawal'
    where t.direction = 'OUTGOING'
)

select
    -- IDs
    c.contractor_profile_id,
    w.withdrawal_id,
    w.transaction_id,
    t.financial_transaction_id as tms_financial_transaction_id,
    t.financial_account_id as tms_financial_account_id,
    p.payment_id as payment_id,

    -- Strings
    w.status as withdrawal_status,
    w.payment_method,
    w.type,
    w.custom_payment_method as withdrawal_custom_payment_method,
    w.country as withdrawal_country,
    p.status as payment_status,
    t.provider as tms_provider_name,
    p.provider as payment_provider_name,
    w.transaction_currency as initial_withdrawal_currency,
    t.type as tms_reconciliation_type,
    p.currency as final_withdrawal_currency, --t.attachment_counter_party_currency as final_withdrawal_currency,
    t.currency as cashout_currency,

    -- Numerics
    w.transaction_amount as initial_withdrawal_amount,
    w.withdrawal_amount_usd as initial_withdrawal_amount_usd,
    r.provider_fixed_revenue as provider_fixed_revenue,
    r.provider_fixed_revenue_usd as provider_fixed_revenue_usd,
    p.fees_exchange_fixed as payment_exchange_fixed_revenue,
    r.provider_variable_revenue as provider_variable_revenue,
    r.provider_variable_revenue_usd as provider_variable_revenue_usd,
    iff(r.revenue_in_local_currency > 0, p.fees_exchange_fixed * (r.revenue_in_usd / r.revenue_in_local_currency), 0) as payment_exchange_fixed_revenue_usd,
    p.fees_exchange_variable as payment_exchange_variable_revenue,
    iff(r.revenue_in_local_currency > 0, payment_exchange_variable_revenue * (r.revenue_in_usd / r.revenue_in_local_currency), 0) as payment_exchange_variable_revenue_usd,
    round(p.fees_exchange_variable / w.transaction_amount, 4) as calculated_exchanged_variable_pct,
    --------------------------------------------------
    p.fees_fx_spread as payment_fx_spread_revenue,
    iff(r.revenue_in_local_currency > 0, payment_fx_spread_revenue * (r.revenue_in_usd / r.revenue_in_local_currency), 0) as payment_fx_spread_revenue_usd,
    iff(w.transaction_currency = 'USD', p.fees_user_rate, p.fees_user_rate * nullif(w.conversion_rate,0)) as payment_platform_conversion_applied_rate,
    iff(w.transaction_currency = 'USD', p.fx_rate_currency, p.fx_rate_currency * nullif(w.conversion_rate,0)) as payment_platform_conversion_live_rate,
    round(p.fees_fx_spread / w.transaction_amount, 4) as calculated_deel_variable_fx_spread_pct,
    --------------------------------------------------
    p.amount as final_withdrawal_amount,
    p.amount_usd as final_withdrawal_amount_usd,
    case
        when p.currency = t.currency then 1
        when t.provider = 'dlocal' then t.provider_fx_rate
        when t.provider = 'paysend' then (p.amount / t.amount)
        when t.currency = 'USD' then (p.amount / (t.amount - t.fee))
        else t.provider_fx_rate
    end as provider_applied_rate,
    case
        when t.provider in ('dlocal') then t.provider_official_fx_rate
    end as provider_live_rate,
    t.amount as total_cashout_lc,
    t.usd_amount as total_cashout_usd,
    case
        when p.currency != t.currency and t.market_fx_rate is not null and t.market_fx_rate != 1 then t.market_fx_rate
        when p.currency != t.currency then payment_platform_conversion_live_rate
        else 1
    end as tms_conversion_live_rate,
    case
        when tms_provider_name = 'paysend' and t.currency = 'USD' and t.created_at < '2023-05-01' then 0.01 * total_cashout_lc
        when tms_provider_name = 'paysend' and t.currency = 'USD' and t.created_at >= '2023-05-01' then least(0.01 * total_cashout_lc, 6)
        else t.fee
    end as tms_provider_fixed_fee,
    case
        when tms_provider_name = 'paysend' and t.currency = 'USD' and t.created_at < '2023-05-01' then 0.01 * total_cashout_usd
        when tms_provider_name = 'paysend' and t.currency = 'USD' and t.created_at >= '2023-05-01' then least(0.01 * total_cashout_usd, 6)
        else t.fee * (t.usd_amount / t.amount)
    end as tms_provider_fixed_fee_usd,
    ifnull(t.provider_tax_fee, 0) as tms_provider_tax_fee,
    iff(t.provider_tax_fee_currency = 'USD', tms_provider_tax_fee, tms_provider_tax_fee / nullif(tms_conversion_live_rate, 0)) as tms_provider_tax_fee_usd,
    iff(p.currency = t.currency, false, true) as is_provider_running_fx_conversion,
    case
        when p.currency = t.currency then 0
        when t.provider = 'dlocal' then p.amount * (1 / nullif(t.provider_fx_rate, 0) - 1 / nullif(t.provider_official_fx_rate, 0))
        when t.provider in ('jpmorgan', 'revolut', 'paysend', 'payoneer') then p.amount * (1 / nullif(provider_applied_rate, 0) - 1 / nullif(tms_conversion_live_rate, 0))
        else 0
    end as provider_fx_spread_fee,
    case
        when p.currency = t.currency then 0
        when t.provider = 'dlocal' and t.provider_official_fx_rate is not null then round(1 - (nullif(t.provider_fx_rate, 0) / nullif(t.provider_official_fx_rate, 0)), 4)
        when t.provider = 'dlocal' then round(1 - (nullif(t.provider_fx_rate, 0) / nullif(tms_conversion_live_rate, 0)), 4)
        else 0
    end as calculated_provider_variable_fx_spread_pct,
    case
        when p.currency = t.currency then 0
        when t.provider = 'dlocal' then p.amount * (1 / nullif(t.provider_official_fx_rate, 0) - 1 / nullif(tms_conversion_live_rate, 0))
        when t.provider in ('wise', 'revolut') then p.amount * (1 / nullif(provider_applied_rate, 0) - 1 / nullif(tms_conversion_live_rate, 0))
        else 0
    end as provider_fx_fee_diff_live_rate,
    case
        when p.currency = 'USD' then 0
        when is_provider_running_fx_conversion = true then p.amount * (1 / tms_conversion_live_rate - 1 / payment_platform_conversion_live_rate)
        when t.provider in ('wise', 'revolut') then p.amount * ((t.usd_amount / t.amount) - (1 / payment_platform_conversion_live_rate))
        else 0
    end as impact_diff_rate_platform_vs_tms,
    iff(r.revenue_in_usd > 0, r.revenue_in_usd, 0) as fintech_revenue_usd,
    (tms_provider_fixed_fee_usd + tms_provider_tax_fee_usd + provider_fx_spread_fee + provider_fx_fee_diff_live_rate + impact_diff_rate_platform_vs_tms) as fintech_cost_usd,
    (coalesce(fintech_revenue_usd, 0) - coalesce(fintech_cost_usd, 0)) as fintech_margin_usd,
    round((initial_withdrawal_amount_usd - total_cashout_usd - fintech_margin_usd), 2) as final_cash_gap_reconciliation_usd,

    -- Booleans
    t.is_reconciled as tms_is_reconciled,
    c.is_internal_deel_contractor,

    -- Dates

    -- Timestamps
    p.created_at as payment_created_at,
    t.created_at as tms_transaction_date

    -- Semi-structured data

from
     {{ ref('fact_withdrawals') }} as w
    left join tms_base_table as t
        on t.deel_platform_id = w.withdrawal_id
    left join {{ ref('fact_payments') }} as p
        on w.transaction_id = p.transaction_id
    left join withdrawals_revenues as r
        on r.transaction_id = p.transaction_id
    left join cte_to_flag_deel_contractors as c
        on c.contractor_profile_id = w.withdrawer_profile_id
    where w.status = 'paid'
        and w.purpose not in ('client_refund')


