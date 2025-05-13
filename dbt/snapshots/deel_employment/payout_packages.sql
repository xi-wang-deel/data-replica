{% snapshot deel_employment__payout_packages_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = true
  )
}}

    select
        {{ dbt_utils.star(source('deel_employment', 'payout_packages')) }}
    from
        {{ source('deel_employment', 'payout_packages') }}

{% endsnapshot %}
