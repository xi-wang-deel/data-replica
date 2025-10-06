-- dim_user.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with final as (

    select
        -- IDs
        user_id,
        user_uuid,

        -- Strings
        email,
        password_digest,
        salt,
        firebase,
        normalized_email,
        source,
        other_source_input,
        ip,
        user_agent,
        finger_print,
        totp_secret,
        affiliate,
        reason_blocked,
        blocked_comment,
        last_login_method,
        user_contract_classifier,
        backup_email,
        other_source,
        preferred_language,

        -- Booleans
        has_2fa,
        has_mfa,
        can_fallback_to_email_otp,
        is_blocked,
        totp_used_and_then_disabled,
        is_backup_email_verified,
        has_active_direct_reports,

        -- Integers
        totp_retry,
        attempts,
        unique_profiles_per_user,

        -- Timestamps
        created_at,
        updated_at,
        verified_at,
        logged_out_at,
        resetted_at,
        password_changed_at,
        last_login_timestamp,
        backup_email_verified_at,
        mfa_first_enabled_at,
        mfa_last_disabled_at,

        -- Note: These flags were for a survey in 2024 and can likely be removed.
        was_seed_user_used_in_survey,
        was_amplitude_user_used_in_survey

    from {{ ref('int_user') }}

)

select *
from final
