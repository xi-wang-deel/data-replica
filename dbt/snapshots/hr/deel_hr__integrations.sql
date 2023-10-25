{% snapshot deel_hr__integrations_snapshot %}

{{ config(
    tags = ['do_not_run'],
    target_schema = 'deel_hr',
    unique_key = 'hr_integration_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}
-- TODO: Change bck to timestamp strategy
    select
        id as hr_integration_id,
        -- serviceid as service_id, -- Removed from PG
        lower(type) as type,
        lower(status) as status,
        creatorreference as creator_reference,
        organizationreference,
        auth,
        settings,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_hr', 'integrations') }}
    where try_to_number(hr_integration_id) is not null


{% endsnapshot %}
