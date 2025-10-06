-- int_looker_users.sql

{{
  config(
    materialized = 'view',
    schema = 'data_internal',
    tags = ['daily']
  )
}}

with looker_users as (
    select *
    from {{ ref('stg_looker_deel__users') }}
),

looker_user_credential_embed as (
    select *
    from {{ ref('stg_looker_deel__user_credential_embed') }}
),

final as (
    select
        -- IDs
        u.user_id,

        -- Strings
        u.user_email,

        -- Booleans
        u.is_disabled,
        u.is_presumed_looker_employee,
        u.is_verified_looker_employee,
        coalesce(luce.is_embedded_user, false) as is_embedded_user,

        -- Timestamps
        u.google_login_at,
        u.email_login_at,
        u.saml_login_at,
        u.max_login_at,
        u._fivetran_synced

    from looker_users as u
        left join looker_user_credential_embed as luce
            on u.user_id = luce.user_id
)

select *
from final
