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
        cast(unique_key as string) as unique_key,
        transaction_id,
        journal_entry_id,
        reversal_transaction_id,

        account_number,
        year(transaction_date) as transaction_year,
        usd_amount,
        lc_amount,
        subsidiary_currency_amount,

        account_name,
        account_type,
        parent_account_number,
        account_description,
        account_subsidiary_name,
        account_subsidiary_full_name,
        transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        currency,
        subsidiary_currency,
        transaction_line_memo,
        account_category,

        case when reversal_date is null then 'je_standard' else 'je_reversal' end as transaction_type,

        transaction_date,
        reversal_date,
        posting_date,
        _fivetran_synced

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        usd_amount is not null
        and usd_amount <> 0

    union all

    select
        cast(unique_key as string) as unique_key,
        transaction_id,
        journal_entry_id,
        reversal_transaction_id,

        account_number,
        year(transaction_date) as transaction_year,
        usd_amount,
        lc_amount,
        subsidiary_currency_amount,

        account_name,
        account_type,
        parent_account_number,
        account_description,
        account_subsidiary_name,
        account_subsidiary_full_name,
        transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        transaction_currency as currency,
        subsidiary_currency,
        transaction_line_memo,
        account_category,

        case when reversal_date is null then 'fx_reevaluation_standard' else 'fx_reevaluation_reversal' end as transaction_type,

        transaction_date,
        reversal_date,
        posting_date,
        _fivetran_synced

    from {{ ref('int_netsuite_fx_reevaluation') }}
    where
        usd_amount is not null
        and usd_amount <> 0
),

final as (
    select
        -- IDs
        unique_key,
        transaction_id,
        journal_entry_id,
        parent_account_number,
        reversal_transaction_id,
        -- Strings
        account_name,
        account_type,
        account_description,
        account_subsidiary_name,
        account_subsidiary_full_name,
        transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        transaction_type,
        currency,
        account_category,
        subsidiary_currency,
        transaction_line_memo,

        -- Numerics
        account_number,
        transaction_year,
        usd_amount,
        lc_amount,
        subsidiary_currency_amount,
        -- Booleans

        -- Dates
        -- Timestamps
        transaction_date,
        reversal_date,
        posting_date,
        _fivetran_synced

        -- Semi-structured data
    from data_union
)

select *
from final
