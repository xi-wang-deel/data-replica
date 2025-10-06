-- int_netsuite_by_fx_reevaluation_account_receivable

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'netsuite_fx_reevaluation_unique_id',
    tags = ['hourly']
  )
}}

with fx_reevaluation as (
    select
        unique_key as netsuite_fx_reevaluation_unique_id,
        transaction_date as netsuite_fx_reevaluation_transaction_date,
        posting_date as netsuite_fx_reevaluation_posting_date,
        reversal_date as netsuite_fx_reevaluation_reversal_date,
        usd_amount as netsuite_fx_reevaluation_usd_amount

    from {{ ref('int_netsuite_fx_reevaluation') }}
    where account_number = '131001'
),

final as (
    select
        -- IDs
        netsuite_fx_reevaluation_unique_id,

        -- Strings

        -- Numerics
        netsuite_fx_reevaluation_usd_amount,

        -- Booleans

        -- Dates
        netsuite_fx_reevaluation_transaction_date,
        netsuite_fx_reevaluation_posting_date,
        netsuite_fx_reevaluation_reversal_date

        -- Timestamps

        -- Semi-structured data

    from fx_reevaluation
)

select * from final
