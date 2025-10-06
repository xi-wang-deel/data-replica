-- fact_treasury_unreconciled_transactions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly'],
    enabled = false
) }}

with dim_date as (
    select date_time
    from
        {{ ref('dim_date') }}
    where
        date_time >= '2022-01-01'
        and date_time <= current_date()
),

transactions_snapshot as (
    select
        financial_account_id,
        reconciliation_id,
        financial_transaction_id,
        creator_type,
        dbt_valid_from as transactions_dbt_valid_from,
        dbt_valid_to as transactions_dbt_valid_to
    from
        {{ ref('treasury_financial_transactions_snapshot') }}
),

fact_treasury_reconciliations as (
    select
        created_at,
        is_reconciled,
        reconciliation_id,
        dbt_valid_from as reconciliations_dbt_valid_from,
        dbt_valid_to as reconciliations_dbt_valid_to
    from
        {{ ref('treasury_reconciliations_snapshot') }}
),

dim_treasury_account as (
    select
        financial_account_id,
        name as treasury_account_name
    from
        {{ ref('dim_treasury_account') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transactions_snapshot.financial_transaction_id', 'dim_date.date_time', 'transactions_snapshot.reconciliation_id']) }} as surrogate_key,
        transactions_snapshot.financial_account_id,
        transactions_snapshot.reconciliation_id,
        transactions_snapshot.financial_transaction_id,

        -- Strings
        transactions_snapshot.creator_type,
        dim_treasury_account.treasury_account_name,

        -- Numerics
        -- Booleans
        fact_treasury_reconciliations.is_reconciled,

        -- Dates
        -- Timestamps
        dim_date.date_time,
        fact_treasury_reconciliations.created_at

        -- Semi-structured data

    from
        dim_date --driving table to have all dates
        left join transactions_snapshot
            on dim_date.date_time >= transactions_snapshot.transactions_dbt_valid_from
            and (dim_date.date_time < transactions_snapshot.transactions_dbt_valid_to
            or transactions_snapshot.transactions_dbt_valid_to is null) -- for all dates, add when the transactions was active in the snapshot table
        left join fact_treasury_reconciliations
            on transactions_snapshot.reconciliation_id = fact_treasury_reconciliations.reconciliation_id
            and dim_date.date_time >= fact_treasury_reconciliations.reconciliations_dbt_valid_from
            and (dim_date.date_time < fact_treasury_reconciliations.reconciliations_dbt_valid_to
            or fact_treasury_reconciliations.reconciliations_dbt_valid_to is null) -- for all dates, add when the reconciliation was active in the snapshot table
        left join dim_treasury_account
            on transactions_snapshot.financial_account_id = dim_treasury_account.financial_account_id
    where
    --we only need transactions created 7 days prior the reference date (dim_date.date_time), all other transactions can be ignored
        datediff(day,date(fact_treasury_reconciliations.created_at),date(dim_date.date_time)) = 7
)

select *
from final