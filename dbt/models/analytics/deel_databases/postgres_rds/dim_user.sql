-- dim_user.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with users_used_totp as ( -- this CTE is for grabbing a user that ever had totp secret as not null - need to ref historical data points in snapshot
    select distinct user_id
    from {{ ref('user_snapshot') }}
    where
        totp_secret is not null
        and _fivetran_deleted = false

),

used_and_then_disabled_totp as (
    select
        du.user_id,
        du.totp_secret,
        du.totp_secret is null as totp_used_and_then_disabled
    from
        {{ ref('stg_deel_public__users') }} du
        join users_used_totp tot
            on tot.user_id = du.user_id -- get only the users which used totp at any point in time

),

users_login_data as (
    select
        user_id,
        lastlogindata,
        case
            when lastlogindata['password']::timestamp is not null then lastlogindata['password']::timestamp
            else '1900-01-01'::timestamp
        end as password,
        case
            when lastlogindata['google']::timestamp is not null then lastlogindata['google']::timestamp
            else '1900-01-01'::timestamp
        end as google,
        case
            when lastlogindata['totp']::timestamp is not null then lastlogindata['totp']::timestamp
            else '1900-01-01'::timestamp
        end as totp,
        case
            when lastlogindata['okta']::timestamp is not null then lastlogindata['okta']::timestamp
            else '1900-01-01'::timestamp
        end as okta,
        greatest(password,google,totp,okta) as last_login_timestamp_preliminary,
        case
            when lastlogindata is null then null
            when last_login_timestamp_preliminary = password then 'password'
            when last_login_timestamp_preliminary = google then 'google'
            when last_login_timestamp_preliminary = totp then 'totp'
            when last_login_timestamp_preliminary = okta then 'okta'
        end as last_login_method,
        case when last_login_timestamp_preliminary = '1900-01-01 00:00:00.000000000' then null else last_login_timestamp_preliminary end as last_login_timestamp
    from {{ ref('stg_deel_public__users') }}
),

final as (
    select

        -- IDs
        u.user_id,

        -- Strings
        u.email,
        u.password_digest,
        u.salt,
        u.firebase,
        u.normalized_email,
        u.source,
        u.other_source_input,
        u.ip,
        u.user_agent,
        u.finger_print,
        u.totp_secret,
        u.affiliate,
        u.reason_blocked,
        uld.last_login_method,

        -- Booleans
        u.can_fallback_to_email_otp,
        u.is_blocked,
        ud.totp_used_and_then_disabled,

        -- Integers
        u.totp_retry,
        u.attempts,

        -- Timestamps
        u.created_at,
        u.updated_at,
        u.verified_at,
        u.logged_out_at,
        u.resetted_at,
        u.password_changed_at,
        uld.last_login_timestamp

    from
        {{ ref('stg_deel_public__users') }} u
        left join used_and_then_disabled_totp ud
            on ud.user_id = u.user_id
        left join users_login_data uld
            on uld.user_id = u.user_id
)

select *
from final
