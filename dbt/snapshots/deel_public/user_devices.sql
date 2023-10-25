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
        {{ dbt_utils.star(source('deel_public', 'user_devices')) }},
        cast(null as timestamptz) as deleted_at
    from
        {{ source('deel_public', 'user_devices') }}

{% endsnapshot %}
