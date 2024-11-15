-- stg_snowflake_security_monitoring__t_users_archive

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
        email,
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

        -- Timestamps
        created_on as created_at,
        last_success_login,
        expires_at_time,
        locked_until_time,
        run_timestamp

    from {{ source('security_monitoring', 't_users_archive') }}
    -- this username is duplicated for email rachid@deel.com.
    -- We want to keep the other username (RACHID_MACIRI) as it has been created after
    where name != 'RACHID_NACHIRI'
)

select *
from final
