{% snapshot deel_public__hris_workflows_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

    select {{ dbt_utils.star(source('deel_public_stream', 'hris_workflows'), except = ['ARCHIVED_AT', 'CREATED_AT', 'INITIAL_EXECUTION_TIMESTAMP', 'LAST_TRIGGERED_AT', 'MODIFIED_AT', 'NEXT_TRIGGER_AT']) }},
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        archived_at::timestamp_tz as archived_at,
        created_at::timestamp_tz as created_at,
        initial_execution_timestamp::timestamp_tz as initial_execution_timestamp,
        last_triggered_at::timestamp_tz as last_triggered_at,
        modified_at::timestamp_tz as modified_at,
        next_trigger_at::timestamp_tz as next_trigger_at
    from {{ source('deel_public_stream', 'hris_workflows') }}

{% endsnapshot %}
