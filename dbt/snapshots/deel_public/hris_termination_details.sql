{% snapshot deel_public__hris_termination_details_snapshot %}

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
    {{ dbt_utils.star(source('deel_public_stream', 'hris_termination_details'), except = ['CREATION_DATE', 'DESIRED_END_DATE', 'EFFECTIVE_FROM', 'LAST_DATE_OF_WORK']) }},
    cast(null as timestamptz) as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    null::timestamp_tz as end_date,
    null::boolean as confirmed_client_notification,
    null::number as responsibility_assignee,
    creation_date::timestamp_tz as creation_date,
    desired_end_date::timestamp_tz as desired_end_date,
    effective_from::timestamp_tz as effective_from,
    last_date_of_work::timestamp_tz as last_date_of_work
from
    {{ source('deel_public_stream', 'hris_termination_details') }}

{% endsnapshot %}
