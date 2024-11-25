{% snapshot deel_public__country_assignments_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

    select
        {{ dbt_utils.star(source('deel_public', 'country_assignments')) }}
    from
        {{ source('deel_public', 'country_assignments') }}

{% endsnapshot %}
