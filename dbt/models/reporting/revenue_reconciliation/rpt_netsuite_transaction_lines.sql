-- rpt_netsuite_transaction_lines

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_reconciliation',
    tags = ['daily']
) }}

with final as (
    select
        tl.unique_key,

        nsacc.account_number as account_number,
        nsacc.account_description,
        nsacc.account_name,
        nsacc.account_type,
        tl.net_amount * -1 as lc_amount,
        round((tl.net_amount * t.exchange_rate), 2) * -1 as usd_amount,
        1 / nullif(t.exchange_rate, 0) as fx_rate,
        t.exchange_rate as lc_fx_rate,
        c.symbol as currency,

        t.reconciliation_id,
        t.invoice_id,
        t.journal_entry_id,
        t.transaction_id,
        t.transaction_date,
        t.reversal_date
    from
        {{ ref('stg_netsuite_deel__transaction_lines') }} as tl
        left join {{ ref('stg_netsuite_deel__transactions') }} as t
            on tl.transaction_id = t.transaction_id
        left join {{ ref('stg_netsuite_deel__accounts') }} as nsacc
            on tl.account_id = nsacc.account_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as c
            on t.currency_id = c.currency_id
)

select *
from final
