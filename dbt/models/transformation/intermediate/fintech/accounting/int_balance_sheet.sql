-- int_balance_sheet

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with date_spine as ( /*date spine, all accounts for EOM*/
    select distinct
        d.date,
        a.account_id,
        a.account_number,
        a.account_name

    from {{ ref('int_date') }} as d
        cross join {{ ref('int_netsuite_accounts') }} as a

    where
        d.date = last_day(d.date)
        and d.date >= '2020-01-01'
        and d.date <= current_date()
),

cumulative as (
    select
        d.account_number,
        d.account_id,
        f.account_name,
        f.account_type,
        f.account_description,
        f.transaction_subsidiary_name,

        d.date as balance_date,
        sum(case when f.transaction_type = 'je_standard' then f.usd_amount else 0 end) as je_standard_balance_usd,
        sum(case when f.transaction_type = 'je_reversal' then f.usd_amount else 0 end) as je_reversal_balance_usd,
        sum(case when f.transaction_type = 'fx_reevaluation_standard' then f.usd_amount else 0 end) as fx_reevaluation_standard_balance_usd,
        sum(case when f.transaction_type = 'fx_reevaluation_reversal' then f.usd_amount else 0 end) as fx_reevaluation_reversal_balance_usd,
        sum(f.usd_amount) as account_balance_usd
    from date_spine as d
        left join {{ ref('int_netsuite_balance_sheet_transactions') }} as f
            on
                /*
                cumulative balance for each account
                sum all the JE amount before the balance_date
                reversals after the balance_date or a null reversal date
                */
                d.date >= f.posting_date
                and (d.date <= f.reversal_date or f.reversal_date is null)
                and d.account_number = f.account_number
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['account_number', 'account_id', 'transaction_subsidiary_name', 'balance_date']) }} as unique_key,
        account_number,

        -- Strings
        account_name,
        account_type,
        account_description,
        transaction_subsidiary_name,

        -- Numerics
        je_standard_balance_usd,
        je_reversal_balance_usd,
        fx_reevaluation_standard_balance_usd,
        fx_reevaluation_reversal_balance_usd,
        account_balance_usd,
        -- Booleans

        -- Dates
        balance_date
        -- Timestamps

        -- Semi-structured data
    from cumulative
)

select *
from final
