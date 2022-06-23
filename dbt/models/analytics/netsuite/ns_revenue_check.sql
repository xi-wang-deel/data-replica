{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite"],
    unique_key = "journal_entry_key",
    on_schema_change = "sync_all_columns",
) }}

-- test to compare NS Revenue with Data Team Revenue Calculation
-- Missing reconciliation (not necessary for Revenue - Income Accounts)

with revenue_grouping_for_saas as (
    select
        tl.revenue_stream_id,
        tl.revenue_date,
        tl.parent_invoice_id,
        tl.currency,
        tl.fx_rate,
        tl.profile_id,
        sum(tl.revenue_local_currency) as revenue_local_currency,
        sum(tl.revenue_usd) as revenue_usd
    from
        {{ ref('transactional_revenue') }} as tl
    where tl.revenue_stream_id != 5
    group by 1, 2, 3, 4, 5, 6
),

revenue_grouping_for_shield as (
    select
        tl.revenue_stream_id,
        tl.revenue_date,
        tl.parent_invoice_id,
        tl.profile_id,
        sum(tl.revenue_usd) as revenue_usd
    from
        {{ ref('transactional_revenue') }} as tl
    where tl.revenue_stream_id = 5
    group by 1, 2, 3, 4
)

select
    -- NS Dimensions
    ci.journal_entry_key,
    ci.je_event_type,
    ci.entity_id,
    ci.entity_name,
    ci.journal_entry_id,
    ci.transaction_memo,
    ci.account_name,
    ci.account_number,
    ci.deel_platform_legal_entity_id,
    ci.transaction_date,
    ci.currency_name,
    ci.transaction_amount,
    ci.transaction_amount_foreign,
    ci.exchange_rate,
    coalesce(ci.revenue_stream_id, ta.revenue_stream_id, tc.revenue_stream_id, ti.revenue_stream_id, tt.revenue_stream_id, tw.revenue_stream_id) as revenue_stream_id,

    -- Transactional_Revenues Dimensions
    coalesce(ta.revenue_date, tc.revenue_date, ti.revenue_date, tt.revenue_date, tw.revenue_date) as revenue_date,
    coalesce(ta.currency, tc.currency, ti.currency, tt.currency, tw.currency) as currency,
    coalesce(ta.fx_rate, tc.fx_rate, ti.fx_rate, tt.fx_rate, tw.fx_rate) as fx_rate,
    coalesce(ta.revenue_local_currency, tc.revenue_local_currency, ti.revenue_local_currency, tt.revenue_local_currency, tw.revenue_local_currency) as revenue_local_currency,
    coalesce(ta.revenue_usd, tc.revenue_usd, ti.revenue_usd, tt.revenue_usd, tw.revenue_usd) as revenue_usd,
    coalesce(ta.profile_id, tc.profile_id, ti.profile_id, tt.profile_id, tw.profile_id) as profile_id,

    --Checks
    case
        when ci.revenue_stream_id = 5 then null -- deelshield has many currencies that we cannot compare on a parent_level in local_currency
        else iff(ci.transaction_amount = coalesce(ta.revenue_local_currency, tc.revenue_local_currency, ti.revenue_local_currency, tt.revenue_local_currency, tw.revenue_local_currency), true, false)
    end as amount_lc_check,
    iff(ci.transaction_amount_foreign = coalesce(ta.revenue_usd, tc.revenue_usd, ti.revenue_usd, si.revenue_usd, tt.revenue_usd, tw.revenue_usd), true, false) as amount_usd_check,
    iff(ci.exchange_rate = coalesce(ta.fx_rate, tc.fx_rate, ti.fx_rate, tt.fx_rate, tw.fx_rate), true, false) as fx_check,
    iff((ci.transaction_date::date = coalesce(ta.revenue_date, tc.revenue_date, ti.revenue_date, si.revenue_date, tt.revenue_date, tw.revenue_date)::date), true, false) as date_check,
    iff(ci.currency_name = coalesce(ta.currency, tc.currency, ti.currency, tt.currency, tw.currency), true, false) as currency_check,
    iff(ci.deel_platform_legal_entity_id = coalesce(ta.profile_id, tc.profile_id, ti.profile_id, si.profile_id, tt.profile_id, tw.profile_id), true, false) as customer_check,
    ci.updated_at

from
    {{ ref('ns_transactions') }} ci
    left join {{ ref('transactional_revenue') }} ta
        on ta.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name in ('advance', 'repayment')
        and ( ta.advance_id = ci.entity_id or ta.advance_id = ci.repayment_advance_id) --Joining repayments events to advances as well
    left join {{ ref('transactional_revenue') }} tc
        on tc.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'card'
        and tc.card_transaction_id = ci.entity_id
    left join revenue_grouping_for_saas ti
        on ti.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'invoice'
        and ti.parent_invoice_id = ci.entity_id
    left join revenue_grouping_for_shield si
        on si.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'invoice'
        and si.parent_invoice_id = ci.entity_id
    left join {{ ref('transactional_revenue') }} tt
        on tt.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'transaction'
        and tt.transaction_id = ci.entity_id
    left join {{ ref('transactional_revenue') }} tw
        on tw.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'withdrawal'
        and tw.withdrawal_id = ci.entity_id

where
    ci.account_type_name = 'Income'
    and ci.revenue_stream_id is not null -- not sure is necessary
    and ci.deleted_at is null

{% if is_incremental() %}
    and (ci.updated_at > (select max(updated_at) from {{ this }})
    )
    {% endif %}


