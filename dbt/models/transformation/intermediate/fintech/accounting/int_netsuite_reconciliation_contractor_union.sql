-- int_netsuite_reconciliation_contractor_union

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with finance_contracts as (
    select
        contract_id,
        organization_id
    from {{ ref('int_finance_contracts') }}
),

payins as (
    select
        unique_key,
        contract_id,
        ns_journal_entry_id,
        ns_transaction_id,
        ns_profile_id,
        ns_external_id,
        ns_account_number,
        'pay_in' as direction,
        source,
        ns_created_by_email,
        match_case_description,
        amount_usd,
        platform_date,
        ns_transaction_date,
        ns_posting_date,
        ns_reversal_date,
        ns_amount_usd,
        diff_usd

    from {{ ref('int_netsuite_reconciliation_contractor_payins') }}
),

payouts as (
    select
        unique_key,
        contract_id,
        ns_journal_entry_id,
        ns_transaction_id,
        ns_profile_id,
        ns_external_id,
        ns_account_number,
        'pay_out' as direction,
        source,
        ns_created_by_email,
        match_case_description,
        amount_usd,
        platform_date,
        ns_transaction_date,
        ns_posting_date,
        ns_reversal_date,
        ns_amount_usd,
        diff_usd

    from {{ ref('int_netsuite_reconciliation_contractor_withdrawals') }}
),

unioned as (
    select *
    from payins
    union all
    select *
    from payouts
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'direction']) }} as unique_key,
        unique_key as upstream_unique_key,
        u.contract_id,
        fc.organization_id,
        u.ns_journal_entry_id,
        u.ns_transaction_id,
        u.ns_profile_id,
        u.ns_external_id,
        u.ns_account_number,

        -- Strings
        u.direction,
        u.source,
        u.ns_created_by_email,
        u.match_case_description,

        -- Numerics
        u.amount_usd,
        u.ns_amount_usd,
        u.diff_usd,

        -- Booleans

        -- Dates
        u.platform_date,
        u.ns_transaction_date,
        u.ns_posting_date,
        u.ns_reversal_date

        -- Timestamps

        -- Semi-structured data

    from unioned as u
        left join finance_contracts as fc
            on u.contract_id = fc.contract_id
)

select *
from final
