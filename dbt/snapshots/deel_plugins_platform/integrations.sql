{% snapshot deel_plugins_platform__integrations_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'deel_plugins_platform',
    unique_key = 'id',
    strategy = 'check',
    check_cols = ['status', 'activated_at', '_fivetran_deleted']
  )
}}
    select
        {{ dbt_utils.star(source('deel_plugins_platform_stream', 'integrations'), except=["auth", "settings", "activated_at", "created_at", "updated_at"]) }},
        "_meta/op" = 'd' as _fivetran_deleted,
        parse_json(auth) as auth,
        parse_json(settings) as settings,
        activated_at::timestamp_tz as activated_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from
        {{ source('deel_plugins_platform_stream', 'integrations') }}

{% endsnapshot %}
