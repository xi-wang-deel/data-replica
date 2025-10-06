-- fact_profile_events.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with final as (
    select
        profile_event_id,
        profile_id,
        actor_id,
        transaction_id,
        payment_transaction_id,
        withdrawal_id,
        invoice_id,

        actor_type,
        type,
        to_varchar(payload) as payload,
        previous_event_value,
        new_event_value,
        platform,
        device,
        operating_system,
        case
            when otp_provider = 'app' then 'authenticator_app'
            when otp_provider = 'deel_app' then 'native_app'
            else otp_provider
        end as otp_provider,
        case
            when grant_type is null then null
            when grant_type in ('google', 'password', 'mobileapp2FA', 'qr') then grant_type
            else 'SSO'
        end as grant_type,
        case
            when actor_type = 'AdminAgent' and type = 'account.deletion' then 'Deleted by Admin'
            when actor_type = 'Profile' and type = 'account.deletion' then 'Deleted by User'
        end as deletion_type,

        device_screen_height,
        device_screen_width,

        is_using_2fa,

        created_at,
        updated_at
    from {{ ref('stg_deel_public__profile_events') }}
)

select *
from final
