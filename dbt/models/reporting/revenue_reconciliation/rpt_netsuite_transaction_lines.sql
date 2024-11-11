-- rpt_netsuite_transaction_lines

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_reconciliation',
    tags = ['daily']
) }}

with stg_netsuite_deel__transaction_lines as (
    select
        *,
        memo like 'https://admin.deel.network/invoices/single%' as is_tl_memo_invoice,
        iff(is_tl_memo_invoice, replace(memo, 'https://admin.deel.network/invoices/single/', ''), null)::string as transaction_line_invoice_id
    from {{ ref('stg_netsuite_deel__transaction_lines') }}
),

final as (
    select
        -- IDs
        tl.unique_key,
        nsacc.account_number as account_number,
        t.reconciliation_id,
        t.invoice_id,
        t.journal_entry_id,
        t.transaction_id,
        tl.transaction_line_invoice_id,

        -- Strings
        nsacc.account_description,
        nsacc.account_name,
        nsacc.account_type,
        c.symbol as currency,
        tl.memo,
        -- Numerics
        tl.net_amount * -1 as lc_amount,
        round((tl.net_amount * t.exchange_rate), 2) * -1 as usd_amount,
        1 / nullif(t.exchange_rate, 0) as fx_rate,
        t.exchange_rate as lc_fx_rate,

        t.external_id,
        t.link_to_inv,
        -- Booleans

        -- Dates

        -- Timestamps
        t.transaction_date,
        t.reversal_date

        -- Semi-structured data

    from
        stg_netsuite_deel__transaction_lines as tl
        left join {{ ref('stg_netsuite_deel__transactions') }} as t
            on tl.transaction_id = t.transaction_id
        left join {{ ref('stg_netsuite_deel__accounts') }} as nsacc
            on tl.account_id = nsacc.account_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as c
            on t.currency_id = c.currency_id
)

select *
from final
