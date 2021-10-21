{% snapshot user_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'user_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'other_source_input'],
  )
}}

select
    id as user_id,
    signuproute as signup_route,
    email,
    password_digest,
    salt,
    verifiedat as verified_at,
    loggedoutat as logged_out_at,
    resettedat as resetted_at,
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
    reasonblocked as reason_blocked,
    attempts,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'users') }}

{% endsnapshot %}