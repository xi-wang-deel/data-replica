-- rpt_dbc_expiry_events_yearly

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with recursive paid_in_period_expiry as (
    -- calculate amount of paid_in_period credits to expire
    select
        c.*,

        case
            when c.consumption_delta > 0
                then
                    c.consumption_delta - c.elected_to_rollover
            else 0
        end as expired_paid_in_period,
        expired_paid_in_period as expired_paid_in_period_to_date,
        1 as level -- recursion depth

    from {{ ref('rpt_credit_consumption') }} as c
    where expiry_order_number = 1


    union all

    select
        c.*,

        case
            when c.consumption_delta > 0
                then
                    greatest(
                        0,
                        c.consumption_delta
                        - c.elected_to_rollover
                        - r.elected_to_rollover_to_date
                        - r.expired_paid_in_period_to_date
                    )
            else 0
        end as recursive_expired_paid_in_period,
        r.expired_paid_in_period_to_date + recursive_expired_paid_in_period as recursive_expired_paid_in_period_to_date,
        r.level + 1 as level

    from {{ ref('rpt_credit_consumption') }} as c
        inner join paid_in_period_expiry as r
            on
                c.organization_id = r.organization_id
                and c.expiry_order_number = r.expiry_order_number + 1
                and r.level <= 25 -- max recursion depth
),

rollover_expiry as (
    -- rollover credits expire after 12 months if they were not used
    select
        e.*,

        -- compare elections with usage
        coalesce(elections.elected_to_rollover, 0) as elected_to_rollover_time_limit_reached,
        coalesce(sum(usage_p12m.fee_consumption_in_period) + e.fee_consumption_in_period, 0) as credits_used_in_past_12m,
        greatest(0, elected_to_rollover_time_limit_reached - credits_used_in_past_12m) as expired_elected_to_rollover,

        e.expired_paid_in_period + expired_elected_to_rollover as total_expiry

    from paid_in_period_expiry as e

        left join paid_in_period_expiry as elections -- should be 1-to-1 join
            on
                e.organization_id = elections.organization_id
                and e.prepaid_credit_valid_to = elections.prepaid_credit_valid_to + interval '1 year'

        left join paid_in_period_expiry as usage_p12m
            on
                e.organization_id = usage_p12m.organization_id
                and usage_p12m.prepaid_credit_valid_to
                between e.prepaid_credit_valid_to - interval '1 year' + interval '1 day' -- does not include credits used on & before the election date
                and e.prepaid_credit_valid_to - interval '1 day' -- excluding this same period

    group by all
)

select *
from rollover_expiry
