-- fact_profile_events.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with final as (
    select
        profile_event_id,
        profile_id,
        actor_id,
        actor_type,
        type,
        to_varchar(payload) as payload,
        previous_event_value,
        new_event_value,
        payment_transaction_id,
        transaction_id,
        withdrawal_id,
        platform,
        device,
        operating_system,
        device_screen_height,
        device_screen_width,
        created_at,
        updated_at,
        case
            when actor_type = 'AdminAgent' and type = 'account.deletion' then 'Deleted by Admin'
            when actor_type = 'Profile' and type = 'account.deletion' then 'Deleted by User'
        end as deletion_type
    from {{ ref('stg_deel_public__profile_events') }}
)

select *
from final
