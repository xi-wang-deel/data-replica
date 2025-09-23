{% snapshot deel_public__user_devices_snapshot %} -- noqa: PRS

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
        {{ dbt_utils.star(source('deel_public_stream', 'user_devices')) }},
        cast(null as timestamptz) as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from
        {{ source('deel_public_stream', 'user_devices') }}

{% endsnapshot %}
