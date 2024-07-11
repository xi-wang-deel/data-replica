-- int_premium_activity.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'deel_shield',
    tags = ['daily']
  )
}}

-- Get all premium contracts
with premium_contracts as (
    select *
    from {{ ref('stg_deel_public__contract_premium_event') }}
),

-- Create date base
date_base as (

    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date between '2021-10-07' and current_date -- this is the earliest date of premium contracts.

),

-- Create activation and deactivation dates for each contract. One contract can be reactivated under a new policy_id.
filtered_ranges as (
    select
        contract_id,
        policy_id,
        max(case when event_type = 'UPGRADE' then effective_at end) as activated_at,
        max(case when event_type = 'DOWNGRADE' then effective_at end) as deactivated_at
    from premium_contracts
    group by 1, 2
),


final as (
    select
        {{ dbt_utils.generate_surrogate_key(['fr.contract_id', 'fr.policy_id', 'ds.date']) }} as unique_key,
        ds.date,
        ds.is_month_last_day_or_now,
        fr.contract_id,
        fr.policy_id,
        fr.activated_at,
        fr.deactivated_at
    from
        date_base as ds
        left join
            filtered_ranges as fr
            on
                ds.date between date_trunc(day, fr.activated_at) and coalesce(fr.deactivated_at, current_date)
)

select *
from final
