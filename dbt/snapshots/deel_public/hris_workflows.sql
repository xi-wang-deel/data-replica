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

    select {{ dbt_utils.star(source('deel_public', 'hris_workflows')) }}
    from {{ source('deel_public', 'hris_workflows') }}

{% endsnapshot %}
