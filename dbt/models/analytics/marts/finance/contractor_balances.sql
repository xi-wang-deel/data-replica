-- contractor_balances.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with contractor_profiles as (
    select
        profile_id,
        is_contractor_blocked
    from {{ ref('dim_profile') }}
    where true
      and profile_type = 'contractor'
      and not is_employee
),

transaction_history as (
    select
        profile_id,
        transaction_id,
        transaction_type,
        transaction_currency,

        -- Transform amounts to negative if it's a pay_out:
        case when transaction_type = 'pay_out' then -1 * amount_local_currency else amount_local_currency end as amount_local_currency,
        case when transaction_type = 'pay_out' then -1 * amount_usd else amount_usd end as amount_usd,

        created_at
    from {{ ref('fact_transactions') }}
    where true
        and profile_id > 0
),

cumulative_balances as (
    select
        profile_id,
        transaction_id,
        transaction_type,
        transaction_currency,

        amount_local_currency,
        amount_usd,

        sum(amount_local_currency) over
            (partition by profile_id, transaction_currency order by created_at) as cumulative_sum_amount_local_currency,
        sum(amount_usd) over
            (partition by profile_id, transaction_currency order by created_at) as cumulative_sum_amount_usd,

        created_at
    from transaction_history
    group by 1, 2, 3, 4, 5, 6, 9
),

final as (
    select
        -- IDs
        cb.profile_id,
        cb.transaction_id,

        -- Strings
        cb.transaction_type,
        cb.transaction_currency,

        -- Numerics
        cb.amount_local_currency::number(30,2) as amount_local_currency,
        cb.amount_usd::number(30,2) as amount_usd,
        cb.cumulative_sum_amount_local_currency::number(30,2) as cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd::number(30,2) as cumulative_sum_amount_usd,

        case when cumulative_sum_amount_local_currency < 0 then rank()
            over (partition by cb.profile_id, cb.transaction_currency, cb.cumulative_sum_amount_local_currency < 0 order by cb.created_at)
                end as negative_local_currency_balance_occurence_counter,

        -- Booleans
        (rank() over (partition by cb.profile_id, cb.transaction_currency order by cb.created_at desc) = 1) as is_current_balance,
        cp.is_contractor_blocked,

        -- Dates

        -- Timestamps
        cb.created_at
    from cumulative_balances as cb
        inner join contractor_profiles as cp
            on cb.profile_id = cp.profile_id
)

select *
from final
