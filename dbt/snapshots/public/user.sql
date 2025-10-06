{% snapshot user_snapshot %} -- noqa: PRS

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'user_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as user_id,
    signuproute as signup_route,
    email,
    password_digest,
    salt,
    verifiedat::timestamp_tz as verified_at,
    loggedoutat::timestamp_tz as logged_out_at,
    resettedat::timestamp_tz as resetted_at,
    firebase,
    normalizedemail as normalized_email,
    blocked as is_blocked,
    source,
    othersource as other_source_input,
    ip,
    useragent as user_agent,
    fingerprint as finger_print,
    totpsecret as totp_secret,
    affiliate,
    null::varchar as reason_blocked,
    attempts,
    createdat::timestamp_tz as created_at,
    updatedat::timestamp_tz as updated_at,
    totpretry as totp_retry,
    can_fallback_to_email_otp,
    password_changed_at::timestamp_tz as password_changed_at,
    lastlogindata,
    backup_email,
    is_backup_email_verified,
    backup_email_verified_at::timestamp_tz as backup_email_verified_at,
    is_backup_email_enabled,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'users') }}

{% endsnapshot %}
