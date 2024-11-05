-- dim_treasury_transfers_automated

{{
    config(
    materialized = 'table',
    unique_key = 'transfers_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

-- Load all the accounts where there is funding task for EOR and GP
with funding_tasks as (
    select
        financial_account_id as funding_task_financial_account_id,
        min(created_at) as first_funding_task_created_at

    from {{ ref('stg_deel_treasury__funding_tasks') }}
    where
        product in ('GP', 'EOR')
        and payout_type in ('GP_SALARY', 'GP_LIABILITIES', 'EOR_SALARY', 'EOR_LIABILITIES', 'GP_OFFCYCLE', 'EOR_OFFCYCLE')
        and transfer_id is not null
    group by all
),

-- Load all transfers
transfers as (
    select
        transfers_id,
        created_at,
        creator_type,
        destination_financial_account_id

    from {{ ref('stg_deel_treasury__transfers') }}
),

-- Load the mapping to get the first date at which an account was mapped
funding_account_mappings as (
    select
        receiver_financial_account_id,
        min(created_at) as mapping_created_at

    from {{ ref('stg_deel_treasury__funding_account_mappings') }}
    group by all
),

-- Join mapping and funding task to determine if a given account already had even one funding task
funding_account_mappings_eor_gp as (
    select
        map.*,
        ft.*,
        iff(ft.funding_task_financial_account_id is not null, true, false) as has_gp_eor_funding_task -- If at least one funding task was initated for this account for EOR and GP.

    from funding_account_mappings as map
        left join funding_tasks as ft on map.receiver_financial_account_id = ft.funding_task_financial_account_id
),

-- Join the transfers with the funding account mapping.
transfers_with_funding_account_mapping as (
    select
        t.*,
        fam.*,
        iff(t.created_at >= fam.mapping_created_at, true, false) as is_transfer_after_mapping, -- If the transaction was created after the mapping was created. Otherwise we can't automate it.
        iff(t.created_at >= fam.first_funding_task_created_at, true, false) as is_transfer_after_first_funding_task, -- If the transaction was created after the first funding task
        iff(t.creator_type = 'System', true, false) as is_transfer_automated -- If the transaction was automated.

    from transfers as t
        left join funding_account_mappings_eor_gp as fam on t.destination_financial_account_id = fam.receiver_financial_account_id
),

transfer_with_boolean_logic as (
    select
        *,
        iff(
            has_gp_eor_funding_task = true
            and is_transfer_after_mapping = true
            and is_transfer_after_first_funding_task = true
            and is_transfer_automated = true,
            true,
            false
        ) as is_eor_gp_automated_transfer,
        iff(has_gp_eor_funding_task = true and is_transfer_after_mapping = true and is_transfer_after_first_funding_task = true, true, false)
            as is_eor_gp_eligible_transfer

    from transfers_with_funding_account_mapping
),

final as (
    select
        -- IDs
        transfers_id,

        -- Strings

        -- Numerics

        -- Booleans
        has_gp_eor_funding_task,
        is_transfer_after_mapping,
        is_transfer_after_first_funding_task,
        is_transfer_automated,
        is_eor_gp_automated_transfer,
        is_eor_gp_eligible_transfer,

        -- Dates

        -- Timestamps
        mapping_created_at,
        first_funding_task_created_at

        -- Semi-structured data

    from transfer_with_boolean_logic
)

select * from final
