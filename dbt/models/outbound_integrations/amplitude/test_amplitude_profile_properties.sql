-- test_amplitude_profile_properties.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key='user_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily'],
    post_hook = [
        'alter table {{ this }} set data_retention_time_in_days = 7',
        'alter table {{ this }} set change_tracking = true'
    ]
) }}
 -- noqa: disable=LT02
with users as (
    select distinct
        user_uuid::string as user_uuid,
        user_id as internal_user_id,
        iff(
            length(user_id) < 5,
            lpad(user_id, 5, '@'),
            user_id::varchar
        ) as deel_user_id,
        normalized_email
    from {{ ref('dim_user') }}
    where user_uuid in ('19fc8f33-9914-4c93-9718-1fd7c7e0cb91', 'ad47e779-35de-4b0c-bc18-675c286ff26b')
),

profiles as (
    select
        user_id::string as user_id,
        phone_number
    from {{ ref('dim_profile') }}
    where
        phone_number is not null
        {% if is_incremental() %}
            and created_at >= (select dateadd(day, -1, max(updated_at)) from {{ this }})
        {% endif %}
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
        sha2_binary(users.normalized_email, 256) as hashed_email,
        sha2_binary(profiles.phone_number, 256) as hashed_phone_number,
        users.deel_user_id as deel_user_id,
        case
            when users.user_uuid = 'ad47e779-35de-4b0c-bc18-675c286ff26b' then 'test cdc 1'
            else 'test cdc'
        end as cq_label,
        current_timestamp as updated_at
    from
        users
        left join profiles
            on users.internal_user_id = profiles.user_id
        inner join amplitude_events
            on
                users.user_uuid = amplitude_events.user_uuid
    qualify row_number() over (partition by user_id order by updated_at desc) = 1
)

select * from final
