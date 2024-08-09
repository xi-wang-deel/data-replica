-- sorted_activity_history.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'stripe_sorted',
    tags = ['sorted','daily']
  )
}}

with date_base as (

    select
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now

    from {{ ref('dim_date') }}

    -- excluding future dates
    where date <= current_date()

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['sh.subscription_id', 'db.date']) }} as unique_key,
        db.date,
        db.is_month_last_day_or_now,
        sh.*

    from date_base as db
        left join {{ ref('stg_stripe_sorted__subscription_history') }} as sh

        -- counting as active if the dim_date falls within the span when the subscription was active
            on db.date between date(sh.created_at) and coalesce(date(sh.canceled_at), current_date())

            -- filtering for only the active logs of subscription history
            and sh.is_record_active = 'TRUE'

            -- excluding trial periods
            and (sh.trial_started_at is null and sh.trial_ended_at is null)

)

select *
from final

-- order by date
order by
    1 desc
