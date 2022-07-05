{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    unique_key = "journal_entry_key",
    on_schema_change = "sync_all_columns",
) }}

-- test to compare NS Revenue with Data Team Revenue Calculation
-- entity_name reconciliation from JE is Missing (not necessary for Revenue - Income Accounts)

with parent_invoice_rollup as (
    select
        revenue_stream_id,
        parent_invoice_id,
        sum(revenue_local_currency) as revenue_local_currency,
        sum(revenue_usd) as revenue_usd
    from {{ ref('transactional_revenue') }}
    where parent_invoice_id is not null
    group by 1, 2
),

parent_invoice as (
    select
        p.revenue_stream_id,
        p.parent_invoice_id,
        i.paid_at::date as revenue_date,
        i.currency,
        i.fx_rate,
        i.client_profile_id as profile_id,
        p.revenue_local_currency,
        p.revenue_usd
    from
        parent_invoice_rollup as p
        join {{ ref('fact_invoices') }} as i
            on p.parent_invoice_id = i.invoice_id
)

select
    -- NS Dimensions
    ci.journal_entry_key,
    ci.journal_entry_id,
    ci.revenue_stream_id,
    ci.entity_id,
    ci.repayment_advance_id,
    ci.entity_name,
    ci.je_event_type,
    ci.deel_platform_legal_entity_id,
    
    ci.transaction_memo,
    ci.account_name,
    ci.account_number,
    
    ci.transaction_date,
    ci.currency_name,
    ci.transaction_amount,
    ci.transaction_amount_foreign,
    ci.exchange_rate,

    -- Transactional_Revenues Dimensions
    coalesce(ta.profile_id, rp.profile_id, tci.profile_id, tc.profile_id, pi.profile_id, tt.profile_id, tw.profile_id, i.profile_id) as profile_id,
    coalesce(ta.revenue_date, rp.revenue_date, tci.revenue_date, tc.revenue_date, pi.revenue_date, tt.revenue_date, tw.revenue_date, i.revenue_date) as revenue_date,
    coalesce(ta.currency, rp.currency, tci.currency, tc.currency, pi.currency, tt.currency, tw.currency, i.currency) as currency,
    coalesce(ta.fx_rate, rp.fx_rate, tci.fx_rate, tc.fx_rate, pi.fx_rate, tt.fx_rate, tw.fx_rate, i.fx_rate) as fx_rate,
    coalesce(ta.revenue_local_currency, rp.revenue_local_currency, tci.revenue_local_currency, tc.revenue_local_currency, pi.revenue_local_currency, tt.revenue_local_currency, tw.revenue_local_currency, i.revenue_local_currency) as revenue_local_currency,
    coalesce(ta.revenue_usd, rp.revenue_usd, tci.revenue_usd, tc.revenue_usd, pi.revenue_usd, tt.revenue_usd, tw.revenue_usd, i.revenue_usd) as revenue_usd,

    --Checks
    iff(ci.transaction_amount_foreign = coalesce(ta.revenue_local_currency, rp.revenue_local_currency, tci.revenue_local_currency, tc.revenue_local_currency, pi.revenue_local_currency, tt.revenue_local_currency, tw.revenue_local_currency), true, false) as amount_lc_check,
    iff(ci.transaction_amount = coalesce(ta.revenue_usd, rp.revenue_usd, tci.revenue_usd, tc.revenue_usd, pi.revenue_usd, i.revenue_usd, tt.revenue_usd, tw.revenue_usd), true, false) as amount_usd_check,
    iff(ci.exchange_rate = coalesce(ta.fx_rate, rp.fx_rate, tci.fx_rate, tc.fx_rate, pi.fx_rate, tt.fx_rate, tw.fx_rate), true, false) as fx_check,
    iff((ci.transaction_date::date = coalesce(ta.revenue_date, rp.revenue_date, tci.revenue_date, tc.revenue_date, pi.revenue_date, i.revenue_date, tt.revenue_date, tw.revenue_date)::date), true, false) as date_check,
    iff(ci.currency_name = coalesce(ta.currency, rp.currency, tci.currency, tc.currency, pi.currency, tt.currency, tw.currency), true, false) as currency_check,
    iff(ci.deel_platform_legal_entity_id = coalesce(ta.profile_id, rp.profile_id, tci.profile_id, tc.profile_id, pi.profile_id, i.profile_id, tt.profile_id, tw.profile_id), true, false) as customer_check,
    ci.updated_at

from
    {{ ref('ns_transactions') }} as ci
    left join {{ ref('transactional_revenue') }} as ta
        on ta.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'advance'
        and ta.advance_id = ci.entity_id
    left join {{ ref('transactional_revenue') }} as rp
        on ta.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'repayment'                       ---covers stream 1
        and rp.advance_id = ci.repayment_advance_id
    left join {{ ref('transactional_revenue') }} as tci        ---covers 2,3,4
        on tci.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'card'
        and tci.card_id = ci.entity_id
        and ci.revenue_stream_id in ('2', '3', '4')
    left join {{ ref('transactional_revenue') }} as tc         ---covers 13,14
        on tc.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'card'
        and tc.card_transaction_id = ci.entity_id
        and ci.revenue_stream_id in ('13', '14')
    left join parent_invoice as pi                             --- covers 5,7,11,16,18,19,20,28,29,32,33,34,36,37,38
        on pi.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'invoice'
        and pi.parent_invoice_id = ci.entity_id
    left join {{ ref('transactional_revenue') }} as i          --- covers 8,9,10
        on i.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'invoice'
        and i.invoice_id = ci.entity_id
    left join {{ ref('transactional_revenue') }} as tt         --- covers 6,12
        on tt.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'transaction'
        and tt.transaction_id = ci.entity_id
    left join {{ ref('transactional_revenue') }} as tw         --- covers 15,17,21,22,23,24,25,26,27,30,31
        on tw.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'withdrawal'
        and tw.withdrawal_id = ci.entity_id

where
    ci.account_type_name = 'Income'
    and ci.revenue_stream_id is not null
    and ci.deleted_at is null

{% if is_incremental() %}
    and ci.updated_at > (select max(updated_at) from {{ this }})
{% endif %}


