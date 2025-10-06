{% snapshot eor_time_offs_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_time_off_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as eor_time_off_id,
    null::number as eor_contract_id,
    contract_id,
    requester_id as requester_profile_id,
    reviewer_id as reviewer_profile_id,
    start_date,
    end_date,
    status,
    type,
    description,
    try_to_number(days_used_start_year::varchar) as days_used_start_year,
    try_to_number(days_used_end_year::varchar) as days_used_end_year,
    reason,
    denial_reason,
    is_start_date_half_day,
    is_end_date_half_day,
    requested_at::timestamp_tz as requested_at,
    null::number as requester,
    reviewed_at::timestamp_tz as reviewed_at,
    null::number as reviewer,
    try_to_number(days_used::varchar) as days_used,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    deleted_at::timestamp_tz as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'eor_time_offs') }}

{% endsnapshot %}
