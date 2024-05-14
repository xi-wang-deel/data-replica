-- stg_snowflake_security_monitoring__users_active.sql

{{
  config(
    materialized = 'table',
    schema = 'snowflake_security_monitoring',
    tags = ['daily']
  )
}}

with final as (
    select

        -- Strings
        name,
        login_name,
        display_name,
        first_name,
        last_name,
        nullif(email, '') as email,
        comment,
        default_warehouse,
        default_namespace,
        default_role,
        default_secondary_roles,
        owner,
        run_id,
        ext_authn_uid,

        -- Numerics
        mins_to_unlock,
        days_to_expiry,
        mins_to_bypass_mfa,

        -- Booleans
        disabled,
        must_change_password,
        snowflake_lock,
        ext_authn_duo,
        has_password,
        has_rsa_public_key,
        iff(nullif(email, '') is null or email = 'deel_data@letsdeel.com', true, false) as is_service_user,

        -- Timestamps
        created_on as created_at,
        last_success_login,
        expires_at_time,
        locked_until_time,
        run_timestamp

    from {{ source('security_monitoring', 'users_active') }}
)

select *
from final
