-- int_netsuite_balance_sheet_transactions

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with data_union as ( /* union JE and FX revaluations */
    select
        transaction_id,
        journal_entry_id,

        account_number,
        year(transaction_date) as transaction_year,
        sum(usd_amount) as usd_amount,

        account_name,
        account_type,
        account_description,
        subsidiary_name,
        case when reversal_date is null then 'je_standard' else 'je_reversal' end as transaction_type,

        transaction_date,
        reversal_date,
        posting_date

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        usd_amount is not null
        and usd_amount <> 0
    group by all

    union all

    select
        transaction_id,
        journal_entry_id,

        account_number,
        year(transaction_date) as transaction_year,
        sum(usd_amount) as usd_amount,

        account_name,
        account_type,
        account_description,
        subsidiary_name,
        case when reversal_date is null then 'fx_reevaluation_standard' else 'fx_reevaluation_reversal' end as transaction_type,

        transaction_date,
        reversal_date,
        posting_date
    from {{ ref('int_netsuite_fx_reevaluation') }}
    where
        usd_amount is not null
        and usd_amount <> 0
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'journal_entry_id', 'subsidiary_name', 'transaction_type','account_number']) }}
            as unique_key,
        transaction_id,
        journal_entry_id,

        -- Strings
        account_name,
        account_type,
        account_description,
        subsidiary_name,
        transaction_type,

        -- Numerics
        account_number,
        transaction_year,
        usd_amount,
        -- Booleans

        -- Dates
        -- Timestamps
        transaction_date,
        reversal_date,
        posting_date

        -- Semi-structured data
    from data_union
)

select *
from final
