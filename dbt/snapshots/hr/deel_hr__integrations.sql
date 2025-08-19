{% snapshot deel_hr__integrations_snapshot %}

{{ config(
    tags = ['do_not_run'],
    target_schema = 'deel_hr',
    unique_key = 'hr_integration_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

-- DEPRECATED, WILL BE REMOVED

    select
        id as hr_integration_id,
        -- serviceid as service_id, -- Removed from PG
        lower(type) as type,
        lower(status) as status,
        creatorreference as creator_reference,
        organizationreference_old as organizationreference,
        auth,
        settings,
        createdat as created_at,
        updatedat as updated_at,
        -- removed from source
        null::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at as _fivetran_synced
    from {{ source('deel_hr_stream', 'integrations') }}
    where try_to_number(hr_integration_id) is not null


{% endsnapshot %}
