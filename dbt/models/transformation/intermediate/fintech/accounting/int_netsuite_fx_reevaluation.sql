-- int_netsuite_fx_reevaluation

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['t.transaction_id', 'tal.transaction_line_id']) }} as unique_key,
        t.transaction_id,
        tal.transaction_line_id,
        t.journal_entry_id,

        -- Strings
        nsacc.account_description,
        nsacc.account_name,
        nsacc.account_type,
        nsacc.account_number as account_number,
        sub.subsidiary_name,

        -- Numerics
        tal.amount * -1 as usd_amount,

        -- Dates
        t.transaction_date,
        t.reversal_date,
        ap.posting_date

    from {{ ref('stg_netsuite_deel__transactions') }} as t
        left join {{ ref('stg_netsuite_deel__transaction_lines') }} as tl
            on t.transaction_id = tl.transaction_id
        left join {{ ref('stg_netsuite_deel__accounting_period') }} as ap
            on t.posting_period_id = ap.posting_period_id
        left join {{ ref('stg_netsuite_deel__accounts') }} as nsacc
            on tl.account_id = nsacc.account_id
        left join {{ ref('stg_netsuite_deel__transaction_accountingline') }} as tal
            on
                tl.transaction_id = tal.transaction_id
                and tl.transaction_line_id = tal.transaction_line_id
        left join {{ ref('stg_netsuite_deel__previous_transaction_accountingline_link') }} as ptal
            on
                t.transaction_id = ptal.next_doc
                and t.transaction_id = ptal.next_line_id
        left join {{ ref('stg_netsuite_deel__subsidiary') }} as sub
            on tl.subsidiary_id = sub.subsidiary_id
    where
        t.type = 'FxReval'
        and tal.transaction_line_id > 0
)

select *
from final
