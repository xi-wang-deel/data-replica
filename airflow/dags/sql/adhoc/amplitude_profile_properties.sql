drop table if exists outbound_integrations.amplitude.amplitude_profile_properties;

create table outbound_integrations.amplitude.amplitude_profile_properties as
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
    from analytics.core.dim_user
    where user_uuid in ('19fc8f33-9914-4c93-9718-1fd7c7e0cb91', 'ad47e779-35de-4b0c-bc18-675c286ff26b')
),

profiles as (
    select
        user_id::string as user_id,
        phone_number
    from ANALYTICS.core.dim_profile
    where
        phone_number is not null
),

amplitude_events as (
    select distinct user_uuid
    from TRANSFORMATION.marketing.int_amplitude_events
    where
        user_uuid is not null
),

final as (
    select distinct
        users.user_uuid as user_id,
        sha2_binary(users.normalized_email, 256) as hashed_email,
        sha2_binary(profiles.phone_number, 256) as hashed_phone_number,
        users.deel_user_id as deel_user_id,
        'test cdc' as cq_label,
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
;

alter table outbound_integrations.amplitude.amplitude_profile_properties set data_retention_time_in_days = 7;

alter table outbound_integrations.amplitude.amplitude_profile_properties set change_tracking = true;