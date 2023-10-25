{% snapshot deel_hr__resources_snapshot %} -- noqa: PRS

{{ config(
    tags = ['hourly', 'hr_snapshot', 'snapshot'],
    target_schema = 'deel_hr',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

    select
        {{ dbt_utils.star(source('deel_hr', 'resources')) }}
    from
        {{ source('deel_hr', 'resources') }}
    where try_to_number(integration_id) is not null

{% endsnapshot %}
