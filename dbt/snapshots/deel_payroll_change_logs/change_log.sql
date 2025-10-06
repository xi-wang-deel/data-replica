{% snapshot deel_payroll_change_logs__change_log_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_payroll_change_logs',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_payroll_change_logs_stream', 'change_log'), except=["audit_timestamp_clk", "effective_date", "sync_updated_at", "created_at", "updated_at"]) }},
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    audit_timestamp_clk::timestamp_tz as audit_timestamp_clk,
    effective_date::timestamp_tz as effective_date,
    sync_updated_at::timestamp_tz as sync_updated_at

from
    {{ source('deel_payroll_change_logs_stream', 'change_log') }}

{% endsnapshot %}
