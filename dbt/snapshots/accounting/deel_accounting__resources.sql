{% snapshot deel_accounting__resources_snapshot %}

{{ config(
    tags = ['hourly', 'hr_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

    select
        coalesce(old_id::text, id::text)::number(38,0) as id, -- coalesce used to correct primary key change in Nov 2023
        reference,
        integration_id,
        data,
        updated_at,
        created_at,
        type,
        is_synced,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_accounting', 'resources') }}

    where _fivetran_deleted = false

{% endsnapshot %}
