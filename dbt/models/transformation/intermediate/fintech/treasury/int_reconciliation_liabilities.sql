-- int_reconciliation_liabilities

{{ config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with base_tms as (
    select
        itt.financial_transaction_id,
        itt.reconciliation_id as tms_reconciliation_id,
        itt.amount as transaction_amount_lc,
        itt.usd_amount as transaction_amount_usd,
        itt.fee,
        itt.creator_type,
        itt.created_at as transaction_created_at,
        itt.created_at::date as transaction_created_date,
        itt.direction,
        itt.financial_account_id,
        itt.currency as transaction_currency,
        itr.is_reconciled,
        itr.deel_platform_id,
        itr.deel_platform_oid,
        itr.deel_platform_type

    from {{ ref('int_treasury_transactions') }} as itt
        left join {{ ref('int_treasury_reconciliations') }} as itr
            on itt.reconciliation_id = itr.reconciliation_id
    where
        itr.deel_platform_type = 'LiabilityReportItem'
        and itr.is_processed = true
),

base_liabilities as (
    select
        deel_liability_report_item_id

    from {{ ref('int_deel_liability_report_items') }}
),

joined as (
    select
        *
    from base_tms as t
        left join base_liabilities as l on t.deel_platform_oid=l.deel_liability_report_item_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['deel_liability_report_item_id', 'financial_transaction_id']) }}
        as unique_key,
        -- IDs
        tms_reconciliation_id,
        deel_liability_report_item_id,
        financial_transaction_id,
        financial_account_id,
        deel_platform_id,
        deel_platform_oid,

        -- Strings
        creator_type,
        direction,
        transaction_currency,
        deel_platform_type,


        -- Numerics
        transaction_amount_lc,
        transaction_amount_usd,
        fee,

        -- Booleans
        is_reconciled,

        -- Dates
        transaction_created_date,

        -- Timestamps
        transaction_created_at

    from joined
)

select * from final
