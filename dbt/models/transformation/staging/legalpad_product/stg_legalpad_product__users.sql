--stg_legalpad_product__users.sql

{{
  config(
    materialized = 'view',
    schema = 'legalpad_product',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as user_id,
        ROLE_ID as user_role_id,

        -- Strings
        TYPE as user_type,
        FIRST_NAME as user_first_name,
        LAST_NAME as user_last_name,
        EMAIL as email,
        STATE as state,
        OLD_EMAIL as old_email,

        -- Booleans
        IS_ACTIVE as is_active,
        IS_VERIFIED as is_verified,
        IS_SUPERUSER as is_superuser,
        IS_TEST as is_test,
        IS_STAFF as is_staff,

        -- Numerics
        PHONE_NUMBER as phone_number,
        LOGIN_ATTEMPTS as login_attempts,

        -- Dates
        DATE_JOINED as date_joined,
        LAST_LOGIN as last_login,
        LAST_LOG_IN as last_log_in,
        LAST_UPDATED_AT as last_updated_at,
        _fivetran_synced
    from {{ source('app2', 'user_userprofile') }}
    where
        _fivetran_deleted = false
    )
select
    *
from
    source