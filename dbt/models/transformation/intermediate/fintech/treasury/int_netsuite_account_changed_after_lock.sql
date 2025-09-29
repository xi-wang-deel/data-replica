-- int_netsuite_account_changed_after_lock

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['daily']
) }}

with financial_account_locks as (
    select
        financial_account_id,
        month,
        last_lock_date as tms_lock_date
    from {{ ref('int_financial_account_locks') }}
    -- last lock date was implemented in july, so we only take records from then
    -- there are still accounts after july that are not locked, so we exclude them
    where
        month >= '2025-06-01'
        and last_lock_date is not null
),

tms_to_netsuite as (
    select distinct
        fal.financial_account_id,
        fal.month,
        fal.tms_lock_date,
        ta.netsuite_account_id
    from financial_account_locks as fal
        left join {{ ref('int_treasury_account') }} as ta
            on fal.financial_account_id = ta.financial_account_id
),

final as (
    select
        ttn.financial_account_id,
        na.account_number,
        ttn.netsuite_account_id,
        ttn.month,
        date_trunc('month', ntl.posting_date)::date as posting_month,
        ntl.journal_entry_id,
        ntl.unique_key as transaction_line_unique_key,
        ntl.transaction_id,
        ntl.transaction_line_id,
        ttn.tms_lock_date,
        ntl.transaction_created_at,
        iff(ntl.transaction_created_at::date = ttn.tms_lock_date::date, 'same_day', 'later_day') as netsuite_transaction_created_on
    from {{ ref('int_netsuite_accounts') }} as na
        inner join tms_to_netsuite as ttn
            on na.account_id = ttn.netsuite_account_id
        left join {{ ref('int_netsuite_transaction_lines') }} as ntl
            on na.account_number = ntl.account_number
    where
        ttn.netsuite_account_id in (select tms_to_netsuite.netsuite_account_id from tms_to_netsuite)
        and date_trunc('month', ntl.posting_date) = ttn.month
        and ntl.transaction_created_at >= ttn.tms_lock_date
)

select *
from final
