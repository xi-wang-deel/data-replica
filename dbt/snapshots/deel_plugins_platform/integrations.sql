{% snapshot deel_plugins_platform__integrations_snapshot %}

{{ config(
    tags = 'daily',
    target_schema = 'deel_plugins_platform',
    unique_key = 'id',
    strategy = 'check',
    check_cols = ['status', 'activated_at', '_fivetran_deleted']
  )
}}

    select
        {{ dbt_utils.star(source('deel_plugins_platform', 'integrations')) }}
    from
        {{ source('deel_plugins_platform', 'integrations') }}

{% endsnapshot %}
