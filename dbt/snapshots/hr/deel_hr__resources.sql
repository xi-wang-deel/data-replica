{% snapshot deel_hr__resources_snapshot %} -- noqa: PRS

{{ config(
    tags = ['do_not_run'],
    target_schema = 'deel_hr',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- DEPRECATED, WILL BE REMOVED
    select
        {{ dbt_utils.star(source('deel_hr', 'resources')) }}
    from
        {{ source('deel_hr_stream', 'resources') }}
    where try_to_number(integration_id) is not null

{% endsnapshot %}
