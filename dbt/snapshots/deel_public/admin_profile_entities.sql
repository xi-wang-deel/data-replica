{% snapshot deel_public__admin_profile_entities_snapshot %}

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
        {{ dbt_utils.star(source('deel_public', 'admin_profile_entities')) }}
    from
        {{ source('deel_public', 'admin_profile_entities') }}

{% endsnapshot %}
