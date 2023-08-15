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
        created_at,
        updated_at
    from {{ ref('stg_deel_public__profile_events') }}
)

select *
from final
