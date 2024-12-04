-- stg_deel_public__users.sql

{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
    )
}}

with final as (
    select

        -- IDs
        id as user_id,
        public_id as user_uuid,

        -- Strings
        email,
        password_digest,
        salt,
        firebase,
        normalizedemail as normalized_email,
        source,
        othersource as other_source_input,
        ip,
        useragent as user_agent,
        fingerprint as finger_print,
        totpsecret as totp_secret,
        affiliate,
        blocked_reason as reason_blocked,
        blocked_comment,
        lastlogindata,
        backup_email,
        othersource as other_source,
        lang as preferred_language,

        -- Booleans
        can_fallback_to_email_otp,
        blocked as is_blocked,
        is_backup_email_verified,

        -- Integers
        totpretry as totp_retry,
        attempts,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        verifiedat as verified_at,
        loggedoutat as logged_out_at,
        resettedat as resetted_at,
        password_changed_at,
        backup_email_verified_at

    from {{ source('deel_public', 'users') }}
    where _fivetran_deleted = false
)

select *
from final
