-- int_user.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
) }}

with ic_contracts_by_user as (
    select
        dp.user_id,
        sum(case when fc.client_signed_at is not null and fc.contractor_signed_at is not null and fc.completed_at is not null then 1 else 0 end)
            as count_completed_ic_contracts,
        sum(case when fc.client_signed_at is not null and fc.contractor_signed_at is not null and fc.completed_at is null then 1 else 0 end)
            as count_in_progress_ic_contracts

    from
        {{ ref('stg_deel_public__profile') }} as dp
        left join {{ ref('stg_deel_public__contract') }} as fc
            on dp.profile_id = fc.contractor_profile_id
    where
        true
        and fc.contract_id is not null
        and dp.user_id > 0
        and fc.contract_type in ('ongoing_time_based', 'payg_milestones', 'payg_tasks', 'pay_as_you_go_time_based')
    group by all
),

-- TODO: delete lines after new NavBar release EoQ2 2024
----
top_nav_users as (
    select distinct user_id
    from {{ ref('top_nav_users_20240313') }}
),

amplitude_users as (
    select distinct user_id
    from {{ ref('int_amplitude_events') }}
    where
        feature = 'Navigation - New'
        and event_at >= '2024-02-01'
),
----

eor_contracts_by_user as (
    select
        dp.user_id,
        sum(case when ec.eor_signed_ea_at is not null and fc.status not in ('in_progress', 'processing_payment') then 1 else 0 end)
            as count_completed_eor_contracts,
        sum(case when fc.status in ('in_progress', 'processing_payment') and fc.actual_end_date is null then 1 else 0 end)
            as count_in_progress_eor_contracts
    from
        {{ ref('stg_deel_public__profile') }} as dp
        left join {{ ref('int_eor_contracts') }} as ec
            on dp.profile_id = ec.worker_profile_id
        left join {{ ref('int_contracts') }} as fc
            on ec.contract_id = fc.contract_id
        left join {{ ref('int_contracts') }} as fce
            on ec.eor_employee_contract_id = fce.contract_id
    where
        true
        and fc.contract_id is not null
        and dp.user_id > 0
        and fc.contract_type = 'eor'
    group by all
),

all_users_with_contract_classifier as (
    select
        u.user_id,
        case
            when
                coalesce(ec.count_in_progress_eor_contracts, 0) > 0
                and coalesce(ic.count_in_progress_ic_contracts, 0) > 0 then 'active_eor_active_contractor'
            when
                coalesce(ec.count_in_progress_eor_contracts, 0) > 0
                and coalesce(ic.count_in_progress_ic_contracts, 0) = 0
                and coalesce(ic.count_completed_ic_contracts, 0) > 0 then 'active_eor_inactive_contractor'
            when
                coalesce(ec.count_in_progress_eor_contracts, 0) = 0
                and coalesce(ec.count_completed_eor_contracts, 0) > 0
                and coalesce(ic.count_in_progress_ic_contracts, 0) > 0 then 'inactive_eor_active_contractor'
            else 'other'
        end as user_contract_classifier
    from
        {{ ref('stg_deel_public__users') }} as u
        left join eor_contracts_by_user as ec
            on u.user_id = ec.user_id
        left join ic_contracts_by_user as ic
            on u.user_id = ic.user_id

),

users_used_totp as ( -- this CTE is for grabbing a user that ever had totp secret as not null - need to ref historical data points in snapshot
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
        {{ ref('stg_deel_public__users') }} as du
        inner join users_used_totp as tot
            on du.user_id = tot.user_id -- get only the users which used totp at any point in time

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
        greatest(password, google, totp, okta) as last_login_timestamp_preliminary,
        case
            when lastlogindata is null then null
            when last_login_timestamp_preliminary = password then 'password'
            when last_login_timestamp_preliminary = google then 'google'
            when last_login_timestamp_preliminary = totp then 'totp'
            when last_login_timestamp_preliminary = okta then 'okta'
        end as last_login_method,
        case when last_login_timestamp_preliminary = '1900-01-01 00:00:00.000000000' then null else last_login_timestamp_preliminary end
            as last_login_timestamp
    from {{ ref('stg_deel_public__users') }}
),

number_profiles as (
    select
        bp.user_id,
        count(distinct bp.profile_id) as unique_profiles_per_user
    from
        {{ ref('stg_deel_public__profile') }} as bp
    group by
        all
),

mfa as (
    select
        user_id,
        min(created_at) as mfa_first_enabled_at,
        max(opted_out_at) as mfa_last_disabled_at,
        count_if(opted_out_at is null) > 0 as is_mfa_active -- A user is active if they have at least one device that has NOT opted out
    from {{ ref('stg_deel_public__mobile_mfa_devices') }}
    group by all
),

hris as (
    select
        user_id,
        max(has_active_direct_reports) as has_active_direct_reports
    from {{ ref('int_hris_profiles') }}
    group by all
),

final as (
    select

        -- IDs
        u.user_id,
        u.user_uuid,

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
        u.blocked_comment,
        uld.last_login_method,
        ucc.user_contract_classifier,
        u.backup_email,
        u.other_source,
        u.preferred_language,

        -- Booleans
        u.totp_secret is not null as has_2fa,
        coalesce(mfa.is_mfa_active, false) as has_mfa,
        u.can_fallback_to_email_otp,
        u.is_blocked,
        ud.totp_used_and_then_disabled,
        u.is_backup_email_verified,
        hris.has_active_direct_reports,

        -- Integers
        u.totp_retry,
        u.attempts,
        np.unique_profiles_per_user,

        -- Timestamps
        u.created_at,
        u.updated_at,
        u.verified_at,
        u.logged_out_at,
        u.resetted_at,
        u.password_changed_at,
        uld.last_login_timestamp,
        u.backup_email_verified_at,
        mfa.mfa_first_enabled_at,
        mfa.mfa_last_disabled_at,
        -- TODO: delete lines after new NavBar release EoQ2 2024
        ----
        iff(top_nav_users.user_id is null, false, true) as was_seed_user_used_in_survey,
        iff(amplitude_users.user_id is null, false, true) as was_amplitude_user_used_in_survey
        ----

    from
        {{ ref('stg_deel_public__users') }} as u
        left join used_and_then_disabled_totp as ud
            on u.user_id = ud.user_id
        left join users_login_data as uld
            on u.user_id = uld.user_id
        left join all_users_with_contract_classifier as ucc
            on u.user_id = ucc.user_id
        left join number_profiles as np
            on u.user_id = np.user_id
        -- TODO: delete lines after new NavBar release EoQ2 2024
        ----
        left join top_nav_users
            on u.user_id = top_nav_users.user_id
        left join amplitude_users
            on u.user_id = amplitude_users.user_id
        left join mfa
            on u.user_id = mfa.user_id
        left join hris
            on u.user_id = hris.user_id
----
)

select *
from final
