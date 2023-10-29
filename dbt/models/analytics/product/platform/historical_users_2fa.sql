-- historical_users_2fa.sql

{{ config(
    schema = 'product',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    unique_key = "historical_user_2fa_id",
    tags = ['daily', 'product'],
    persist_docs = {"relation": true, "columns": true}
) }}


with recursive date_spine as (
    select (current_date - interval '90 day')::date as spine_date
    union all
    select dateadd(day, 1, spine_date)
    from date_spine
    where spine_date < current_date
),

distinct_users as (
    select distinct
        user_snapshot.user_id,
        user_snapshot.updated_at::date as updated_at,
        user_snapshot.totp_secret,
        user_snapshot.email
    from {{ ref('user_snapshot') }} as user_snapshot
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
    order by 1, 2
),

add_logic_for_trusted_devices_historically as (
    select distinct
        upd.spine_date,
        upd.user_id,
        upd.is_2fa_enabled,
        upd.is_90_day_active_user,
        upd.is_personal_email,
        -- 6 days so it can count 7 days in total
        case
            when td.trusted_at_date <= upd.spine_date and coalesce(td.trusted_at_date >= upd.spine_date - interval '6 day', false) = true
                then 1
            else 0
        end as is_7_day_trusted_user_device
    from users_activity_attributes_historically as upd
        left join trusted_devices_historical_data as td
            on upd.user_id = td.user_id
    order by 1, 2, 3
),

final_logic_for_trusted_devices as (
    select
        spine_date,
        user_id,
        is_2fa_enabled,
        is_90_day_active_user,
        is_personal_email,
        coalesce(sum(is_7_day_trusted_user_device) = 1, false) as is_7_day_trusted_user_device -- getting only one value per spine_date
    from add_logic_for_trusted_devices_historically
    group by 1, 2, 3, 4, 5
    order by 1, 2
),

final as (
    select
        {{ dbt_utils.surrogate_key(['final_logic_for_trusted_devices.user_id' 
        , 'final_logic_for_trusted_devices.spine_date']) }} as historical_user_2fa_id,
        final_logic_for_trusted_devices.spine_date,
        final_logic_for_trusted_devices.user_id,
        final_logic_for_trusted_devices.is_2fa_enabled,
        final_logic_for_trusted_devices.is_90_day_active_user,
        final_logic_for_trusted_devices.is_7_day_trusted_user_device,
        final_logic_for_trusted_devices.is_personal_email
    from final_logic_for_trusted_devices
)

select *
from final
