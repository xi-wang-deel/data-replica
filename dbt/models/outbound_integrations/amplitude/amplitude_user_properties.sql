-- amplitude_user_properties.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key='user_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with users as (
    select distinct
        user_uuid,
        user_id as internal_user_id,
        iff(
            length(user_id) < 5,
            lpad(user_id, 5, '@'),
            user_id::varchar
        ) as deel_user_id,
        normalized_email,
        has_active_direct_reports,
        updated_at
    from {{ ref('dim_user') }}
),

profiles as (
    select
        user_id,
        phone_number,
        created_at
    from {{ ref('dim_profile') }}
    where
        phone_number is not null
),

amplitude_events as (
    select distinct user_uuid
    from {{ ref('int_amplitude_events') }}
    where
        user_uuid is not null
    {% if is_incremental() %}
            and event_at >= (select dateadd(day, -1, max(updated_at)) from {{ this }})
    {% endif %}
),

final as (
    select distinct
        users.user_uuid as user_id,
        object_construct(
            'hashed_email', sha2_binary(users.normalized_email, 256),
            'hashed_phone_number', sha2_binary(profiles.phone_number, 256),
            'deel_user_id', users.deel_user_id,
            'has_active_direct_reports', users.has_active_direct_reports
        ) as user_properties,
        current_timestamp as updated_at
    from
        users
        left join profiles
            on
                users.internal_user_id = profiles.user_id
        inner join amplitude_events
            on
                users.user_uuid = amplitude_events.user_uuid
    qualify row_number() over (partition by user_id order by users.updated_at desc, profiles.created_at desc) = 1
)

select * from final
