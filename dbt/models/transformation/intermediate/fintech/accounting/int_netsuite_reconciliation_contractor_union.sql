-- int_netsuite_reconciliation_contractor_union

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with payins as (
    select
        unique_key,
        'pay_in' as direction,
        source,
        match_case_description,
        amount_usd,
        platform_date,
        ns_transaction_date,
        ns_reversal_date,
        ns_amount_usd,
        diff_usd

    from {{ ref('int_netsuite_reconciliation_contractor_payins') }}
),

payouts as (
    select
        unique_key,
        'pay_out' as direction,
        source,
        match_case_description,
        amount_usd,
        platform_date,
        ns_transaction_date,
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

        -- Strings
        direction,
        source,
        match_case_description,

        -- Numerics
        amount_usd,
        ns_amount_usd,
        diff_usd,

        -- Booleans

        -- Dates
        platform_date,
        ns_transaction_date,
        ns_reversal_date

        -- Timestamps

        -- Semi-structured data

    from unioned
)

select *
from final
