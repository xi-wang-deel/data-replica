{% snapshot deel_public__contract_terminations_snapshot %}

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
        {{ dbt_utils.star(source('deel_public', 'contract_terminations')) }}
    from
        {{ source('deel_public', 'contract_terminations') }}

{% endsnapshot %}
