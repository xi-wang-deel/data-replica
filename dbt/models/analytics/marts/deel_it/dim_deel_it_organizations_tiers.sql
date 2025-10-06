-- dim_deel_it_organizations_tiers

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with filtered_organizations_tiers as (

    select
        unique_key,
        organization_id,
        daily_date,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        contract_id,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from {{ ref('int_deel_it_organizations_tiers') }}
    --filtering to most relevant contract per day
    where daily_contract_rank = 1

),

tier_changes as (

    -- Identify when tier status actually changes for each organization
    select
        unique_key,
        organization_id,
        daily_date,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        contract_id,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier,
        -- Detect tier changes by comparing current tier with previous tier
        lag(organization_tier) over (
            partition by organization_id
            order by daily_date
        ) as previous_tier,
        -- Detect tier changes by comparing current tier with next tier
        lead(organization_tier) over (
            partition by organization_id
            order by daily_date
        ) as next_tier
    from filtered_organizations_tiers

),

tier_change_events as (

    -- Select only the dates when tier changes occur
    select
        unique_key,
        organization_id,
        daily_date,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        contract_id,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from tier_changes
    where
        -- Include first record for each organization (no previous tier)
        previous_tier is null
        -- Include records where tier actually changed
        or organization_tier != previous_tier

),

scd2_periods as (

    -- Create SCD2 periods with  valid_from and valid_to dates
    select
        unique_key,
        organization_id,
        daily_date as valid_from,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        contract_id,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier,
        -- Set valid_to to the next tier change date, or NULL if this is the current active period
        lead(daily_date) over (
            partition by organization_id
            order by daily_date
        ) as valid_to
    from tier_change_events

),

final as (

    select
        unique_key,
        organization_id,
        valid_from,
        valid_to,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        contract_id,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from scd2_periods

)

select *
from final
