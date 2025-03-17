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

-- Load all transfers
with transfers as (
    select
        transfers_id,
        created_at,
        creator_type,
        destination_financial_account_id,
        coalesce(max(
            case
                when
                    status = 'EXECUTED'
                    and created_at between dateadd(month, -3, created_at) and created_at
                    then 1
                else 0
            end
        ) over (
            partition by destination_financial_account_id
            order by created_at rows between unbounded preceding and 1 preceding
        ), 0)::boolean as has_transfers_executed_in_last_3_months

    from {{ ref('dim_treasury_transfers') }}
),

-- Load the mapping to get the first date at which an account was mapped
funding_account_mappings as (
    select
        receiver_financial_account_id,
        min(created_at) as mapping_created_at

    from {{ ref('stg_deel_treasury__funding_account_mappings') }}
    group by all
),

treasury_account as (
    select
        financial_account_id,
        account_use

    from {{ ref('dim_treasury_account') }}
),

transfers_enriched as (
    select
        t.*,
        fam.*,
        ta.*,

        -- Destination financial account type
        iff(ta.account_use in ('Pay Out - GP', 'Pay Out - EOR', 'Pay Out - EOR - PYG'), true, false) as is_eor_gp_payout_account,
        iff(ta.account_use = 'Pay Out - Contractors', true, false) as is_ic_payout_account,

        -- Automation booleans
        iff(t.created_at >= fam.mapping_created_at, true, false) as is_transfer_after_mapping, -- If the transaction was created after the mapping was created. Otherwise we can't automate it.
        iff(t.creator_type = 'System', true, false) as is_transfer_automated, -- If the transaction was automated.
        iff(
            is_transfer_after_mapping = true
            and has_transfers_executed_in_last_3_months = true, true, false
        ) as is_transfer_eligibile,
        iff(
            is_transfer_eligibile = true
            and is_transfer_automated = true, true, false
        ) as is_eligibile_transfer_automated

    from transfers as t
        left join funding_account_mappings as fam on t.destination_financial_account_id = fam.receiver_financial_account_id
        left join treasury_account as ta on t.destination_financial_account_id = ta.financial_account_id
),

final as (
    select
        -- IDs
        transfers_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_eor_gp_payout_account,
        is_ic_payout_account,
        is_transfer_after_mapping,
        is_transfer_automated,
        has_transfers_executed_in_last_3_months,
        is_eligibile_transfer_automated,
        is_transfer_eligibile,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        mapping_created_at

    from transfers_enriched
)

select * from final
