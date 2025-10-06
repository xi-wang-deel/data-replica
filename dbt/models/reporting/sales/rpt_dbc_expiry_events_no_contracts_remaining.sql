-- rpt_dbc_expiry_events_no_contracts_remaining

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

-- buffer of 7 days to account for the gap between one contract ending and the next one starting
{% set buffer_days = 7 %}

with prepaid_contracts as (

    select
        organization_id,
        start_date::date as start_date,
        (end_date - interval '1 day')::date as end_date, -- optimization because end_dates in Admin increased by 1 from PDF contract
        least_ignore_nulls(
            case
                when status = 'CANCELLED' then canceled_at
                when status = 'TERMINATED' then updated_at
            end,
            end_date - interval '1 day'
        )::date as early_end_date,
        status in ('CANCELLED', 'TERMINATED') as is_cancelled_or_terminated
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

cancelled_or_terminated_contract_expiry_events as (

    select distinct
        pc.organization_id,
        pc.early_end_date as prepaid_contract_valid_to

    from prepaid_contracts as pc

    where pc.is_cancelled_or_terminated = true

    -- no valid contract exists in the same contract period
    and not exists (
        select 1
        from prepaid_contracts as pc_valid
        where
            pc_valid.is_cancelled_or_terminated = false
            and pc.organization_id = pc_valid.organization_id
            and pc.end_date >= pc_valid.start_date - interval '{{ buffer_days }} days'
            and pc.end_date <= pc_valid.end_date
    )

    -- no valid contract exists on the date of the early expiry
    and not exists (
        select 1
        from prepaid_contracts as pc_valid
        where
            pc_valid.is_cancelled_or_terminated = false
            and pc.organization_id = pc_valid.organization_id
            and pc.early_end_date >= pc_valid.start_date - interval '{{ buffer_days }} days'
            and pc.early_end_date <= pc_valid.end_date
    )

    -- no cancelled or terminated contract exists in the same start-to-early-end period
    and not exists (
        select 1
        from prepaid_contracts as pc_invalid
        where
            pc_invalid.is_cancelled_or_terminated = true
            and pc.organization_id = pc_invalid.organization_id
            and pc.early_end_date >= pc_invalid.start_date - interval '{{ buffer_days }} days'
            and pc.early_end_date < pc_invalid.early_end_date -- same early_end_date should generate an event
    )
),

valid_contract_expiry_events as (

    select distinct
        pc.organization_id,
        pc.end_date as prepaid_contract_valid_to

    from prepaid_contracts as pc

    where pc.is_cancelled_or_terminated = false

    -- no valid contract exists in the same contract period
    and not exists (
        select 1
        from prepaid_contracts as pc_valid
        where
            pc_valid.is_cancelled_or_terminated = false
            and pc.organization_id = pc_valid.organization_id
            and pc.end_date >= pc_valid.start_date - interval '{{ buffer_days }} days'
            and pc.end_date < pc_valid.end_date -- same end_date should generate an event
    )
),

union_events as (

    select * from cancelled_or_terminated_contract_expiry_events
    union all
    select * from valid_contract_expiry_events

),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'prepaid_contract_valid_to']) }} as unique_key,
        organization_id,
        prepaid_contract_valid_to
    from union_events
)

select * from final
