-- netsuite_account_changed_after_lock

{{
  config(
    materialized = 'view',
    unique_key = 'journal_entry_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        financial_account_id,
        account_number,
        netsuite_account_id,
        month,
        posting_month,
        journal_entry_id,
        transaction_line_unique_key,
        transaction_id,
        transaction_line_id,
        tms_lock_date,
        transaction_created_at,
        netsuite_transaction_created_on
    from {{ ref('int_netsuite_account_changed_after_lock') }}
)

select *
from final
