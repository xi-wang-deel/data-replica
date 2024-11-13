-- stg_looker_deel__users.sql

{{
  config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as user_id,

        -- Strings
        email as user_email,

        -- Booleans
        is_disabled,
        presumed_looker_employee as is_presumed_looker_employee,
        verified_looker_employee as is_verified_looker_employee,

        -- Timestamps
        credentials_google['logged_in_at']::timestamp as google_login_at,
        credentials_email_logged_in_at::timestamp as email_login_at,
        credentials_saml['logged_in_at']::timestamp as saml_login_at,
        array_max([google_login_at, email_login_at, saml_login_at])::timestamp as max_login_at,
        _fivetran_synced

    from {{ source('looker', 'users') }}
    where _fivetran_deleted = false
)

select *
from final
