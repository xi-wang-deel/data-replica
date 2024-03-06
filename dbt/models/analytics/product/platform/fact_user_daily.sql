-- fact_user_daily.sql

{{ config(
    schema = 'product',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    unique_key = 'unique_id',
    tags = ['daily', 'product']
) }}


with recursive date_spine as (
    select (current_date - interval '90 day')::date as spine_date
    union all
    select dateadd(day, 1, spine_date)
    from date_spine
    where spine_date < current_date
),

user_snapshot as (
    select
        id as user_id,
        backup_email,
        backup_email_verified_at,
        email,
        is_backup_email_verified,
        trusted_device_expiry_days,
        lastlogindata,
        totpsecret as totp_secret,
        updatedat as updated_at
    from {{ ref('users_snapshot') }}
),

verified_and_unverified_backup_emails as (
    -- backup email is verified and getting only the latest verified date
    select
        user_id,
        backup_email,
        is_backup_email_verified,
        backup_email_verified_at::date as backup_updated_date
    from user_snapshot
    where backup_email is not null and backup_email_verified_at is not null and is_backup_email_verified = true

    union all

    -- backup email was verified but now is no longer verified, setting backup_email_verified_at as the date it was unverified
    select
        user_id,
        backup_email,
        is_backup_email_verified,
        coalesce(backup_email_verified_at, updated_at)::date as backup_updated_date
    from user_snapshot
    where backup_email is not null and backup_email_verified_at is null and is_backup_email_verified = false
),

verified_emails_deduped as (
    select distinct
        user_id,
        backup_email,
        is_backup_email_verified,
        backup_updated_date
    from verified_and_unverified_backup_emails
    -- if a user has a verified and unverified event on the same day, we want to take the verified one
    qualify row_number() over (partition by user_id, backup_updated_date order by case when is_backup_email_verified then 0 else 1 end) = 1
),

distinct_users as (
    select distinct
        user_snapshot.user_id,
        user_snapshot.updated_at::date as updated_at,
        user_snapshot.totp_secret,
        user_snapshot.email,
        user_snapshot.trusted_device_expiry_days
    from user_snapshot
    where
        user_snapshot.lastlogindata is not null
        -- we have some users which didn't have a login, but have a totp enabled - we want to catch them as well
        or (user_snapshot.lastlogindata is null and user_snapshot.totp_secret is not null)
),

users_activity_attributes_historically as (
    select
        date_spine.spine_date,
        distinct_users.user_id,
        distinct_users.updated_at,
        distinct_users.totp_secret,
        distinct_users.trusted_device_expiry_days,
        case
            when right(distinct_users.email, position('@' in reverse(distinct_users.email)) - 1) in {{ common_email_domains() }} then true
            else false
        end as is_personal_email,
        coalesce(distinct_users.totp_secret is not null, false) as is_2fa_enabled,
        coalesce(distinct_users.updated_at >= date_spine.spine_date - interval '90 day', false) as is_90_day_active_user
    from date_spine
        cross join distinct_users
    -- filtering for only the dates for which we have an updated_at - only the dates after the creation of the user
    where distinct_users.updated_at <= date_spine.spine_date
    qualify row_number() over (partition by date_spine.spine_date, distinct_users.user_id order by distinct_users.updated_at desc) = 1
),

trusted_devices_historical_data as (
    select distinct
        user_devices_snapshot.user_id,
        date_trunc(day, user_devices_snapshot.trusted_at)::date as trusted_at_date
    from {{ ref('deel_public__user_devices_snapshot') }} as user_devices_snapshot
    where user_devices_snapshot.trusted_at is not null
),

add_logic_for_trusted_devices_historically as (
    select distinct
        upd.spine_date,
        upd.user_id,
        upd.is_2fa_enabled,
        upd.is_90_day_active_user,
        upd.is_personal_email,
        upd.trusted_device_expiry_days,
        -- determining if td.trusted_at_date falls within upd.trusted_device_expiry_days before upd.spine_date
        case
            when
                td.trusted_at_date <= upd.spine_date
                and coalesce(td.trusted_at_date >= dateadd(day, -upd.trusted_device_expiry_days, upd.spine_date), false) = true
                then 1
            else 0
        end as is_trusted_user_device
    from users_activity_attributes_historically as upd
        left join trusted_devices_historical_data as td
            on upd.user_id = td.user_id
),

final_logic_for_trusted_devices as (
    select
        spine_date,
        user_id,
        is_2fa_enabled,
        is_90_day_active_user,
        is_personal_email,
        trusted_device_expiry_days,
        coalesce(sum(is_trusted_user_device) = 1, false) as is_trusted_user_device -- getting only one value per spine_date
    from add_logic_for_trusted_devices_historically
        {{ dbt_utils.group_by(6) }} --noqa
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['trusted_devices.user_id', 'trusted_devices.spine_date']) }} as unique_id,
        trusted_devices.spine_date,
        trusted_devices.user_id,
        trusted_devices.is_2fa_enabled,
        trusted_devices.is_90_day_active_user,
        trusted_devices.is_trusted_user_device,
        trusted_devices.is_personal_email,
        trusted_devices.trusted_device_expiry_days,
        -- coalesce so that the first lag value isn't null
        coalesce(
            lag(verified_emails_deduped.is_backup_email_verified) ignore nulls
                over (partition by trusted_devices.user_id order by trusted_devices.spine_date),
            verified_emails_deduped.is_backup_email_verified
        ) as is_backup_email_verified,
        coalesce(
            lag(verified_emails_deduped.backup_updated_date) ignore nulls
                over (partition by trusted_devices.user_id order by trusted_devices.spine_date),
            verified_emails_deduped.backup_updated_date
        ) as backup_updated_date
    from final_logic_for_trusted_devices as trusted_devices
        left join verified_emails_deduped
            on
                trusted_devices.user_id = verified_emails_deduped.user_id
                and trusted_devices.spine_date = verified_emails_deduped.backup_updated_date
)

select *
from final
