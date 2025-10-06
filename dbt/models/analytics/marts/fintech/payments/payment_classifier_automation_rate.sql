-- payment_classifier_automation_rate.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

with payment_transactions as (
    select
        pt.payment_transaction_id,
        pt.description,
        pti.payment_type,
        pt.created_at,
        count(distinct case when pe.actor_id is null and pe.previous_event_value != 'client_payment' then pe.profile_event_id end)
            as total_automated_events,
        count(distinct case when pe.actor_id > 0 then pe.profile_event_id end) as total_manual_events
    from
        {{ ref('fact_payment_transactions') }} as pt
        left join {{ ref('fact_profile_events') }} as pe
            on
                pe.type = 'payments.transaction.payment_type_changed'
                and pt.payment_transaction_id = pe.payment_transaction_id
        left join {{ ref('fact_admin_payment_transaction_info') }} as pti
            on pt.payment_transaction_id = pti.payments_transaction_id
    where
        pt.created_at >= '2022-08-04 00:00:00.000000 +00:00'  -- payments_transaction_classifier deployed
        and pt.type = 'INCOMING'
        and (
            pe.new_event_value != 'client_payment'
            or pe.new_event_value is null
        )
        and pti.payment_type != 'client_payment'
    group by 1, 2, 3, 4
),

aggregate_per_month_and_type as (
    select
        date_trunc('month', created_at) as month,
        payment_type,
        count(*) as total_events,
        sum(case when total_automated_events >= 1 then 1 else 0 end) as total_automated_events,
        sum(case when total_manual_events >= 1 then 1 else 0 end) as total_manual_events,
        sum(case when total_automated_events >= 1 and total_manual_events >= 1 then 1 else 0 end) as total_inaccurate_events
    from payment_transactions
    group by 1, 2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payment_type', 'total_events', 'month']) }} as unique_key,
        -- Strings
        payment_type,

        -- Numerics
        total_events,
        total_automated_events,
        total_manual_events,
        total_inaccurate_events,

        -- Booleans

        -- Dates

        -- Timestamps
        month

        -- Semi-structured data
    from aggregate_per_month_and_type
)

select *
from final
