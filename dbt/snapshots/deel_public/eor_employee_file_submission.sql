{% snapshot deel_public__eor_employee_file_submission_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public_stream', 'eor_employee_file_submission'),
    except=['APPROVED_AT', 'ARCHIVED_AT', 'CREATED_AT', 'REJECTED_AT', 'REJECTION_EMAIL_SENT_AT', 'UPDATED_AT']
    ) }},
    approved_at::timestamp_tz as approved_at,
    archived_at::timestamp_tz as archived_at,
    created_at::timestamp_tz as created_at,
    rejected_at::timestamp_tz as rejected_at,
    rejection_email_sent_at::timestamp_tz as rejection_email_sent_at,
    updated_at::timestamp_tz as updated_at,
    null as deleted_at,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    "_meta/op" = 'd' as _fivetran_deleted
from
    {{ source('deel_public_stream', 'eor_employee_file_submission') }}

{% endsnapshot %}

