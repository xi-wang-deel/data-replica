-- new_amplitude_user_properties.sql

{{ config(
    materialized = 'incremental',
    unique_key='user_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with users as (
    select distinct
        user_uuid as user_id,
        iff(
            length(user_id) < 5,
            lpad(user_id, 5, '@'),
            user_id::varchar
        ) as deel_user_id,
        normalized_email
    from {{ ref('dim_user') }}
),

amplitude_events as (
    select distinct
        user_id,
        current_timestamp as updated_at
    from {{ ref('int_amplitude_events') }}
    where
        user_id is not null
    {% if is_incremental() %}
        and event_at >= (select dateadd(day, -1, max(updated_at)) from {{this}})
    {% endif %}
),

final as (
    select distinct
        users.user_id,
        amplitude_events.updated_at,
        object_construct(
            'hashed_email', sha2_binary(users.normalized_email, 256),
            'deel_user_id', users.deel_user_id
        ) as user_properties
    from
        users
        inner join amplitude_events
            on
                users.user_id = amplitude_events.user_id
)

select * from final
