{% snapshot deel_employment__payroll_events_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    enabled = true
  )
}}

    select
        {{ dbt_utils.star(source('deel_employment_stream', 'payroll_events'), except = ['updated_at', 'created_at', 'lock', 'metadata', 'start']) }},
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_ntz as updated_at,
        created_at::timestamp_ntz as created_at,
        lock::timestamp_tz as lock,
        "start" as "START",
        parse_json(metadata) as metadata
    from
        {{ source('deel_employment_stream', 'payroll_events') }}

{% endsnapshot %}
