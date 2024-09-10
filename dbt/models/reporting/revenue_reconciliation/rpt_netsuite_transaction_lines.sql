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
        t.exchange_rate,

        t.reconciliation_id,
        t.invoice_id,
        t.journal_entry_id,
        t.transaction_id,
        t.transaction_date,
        t.reversal_date
    from
        {{ ref('stg_netsuite_deel__transactions') }} as t
        left join {{ ref('stg_netsuite_deel__transaction_lines') }} as tl
            on t.transaction_id = tl.transaction_id
        left join {{ ref('stg_netsuite_deel__accounts') }} as nsacc
            on tl.account_id = nsacc.account_id
)

select *
from final
