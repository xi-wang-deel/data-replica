-- stg_deel_engage__users

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'user_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}


with final as (
    select
        -- IDs
        id as user_id,
        uuid as user_uuid,
        sendinblue_contact_id,

        -- Strings
        email,
        encrypted_password,
        reset_password_token,
        confirmation_token,
        unconfirmed_email,
        first_name,
        last_name,
        utm_source,
        utm_campaign,
        utm_content,
        utm_medium,
        mailchimp_subscriber_hash,
        preferred_locale,
        unlock_token,

        -- Numerics
        sign_in_count,
        failed_attempts,

        -- Booleans

        -- Dates

        -- Timestamps
        reset_password_sent_at,
        remember_created_at,
        current_sign_in_at,
        last_sign_in_at,
        confirmed_at,
        confirmation_sent_at,
        created_at,
        updated_at,
        deleted_at,
        locked_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('zavvy_public', 'users') }}
    where
        _fivetran_deleted = false
)

select *
from final
