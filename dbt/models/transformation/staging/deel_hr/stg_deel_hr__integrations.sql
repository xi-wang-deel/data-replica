{{ config(
    materialized = "view",
    schema = "deel_hr",
    tags = ["hourly", "transform"]
) }}

select
    -- Primary Key
    hr_integration_id as integration_id,

    -- Foreign Keys
    creator_reference as creator_profile_id,
    organizationreference as organization_id,

    -- Strings
    type,
    status,
    case
        when type in ('bamboohr', 'bamboohrgp', 'hibob', 'workday', 'roots')
            then 'hris'
        when type in ('lever', 'greenhouse', 'ashbyhq', 'workable')
            then 'ats'
        when type in ('expensify')
            then 'expense management'
        when type in ('slack')
            then 'company communications'
    end as category,

    -- Booleans
    case
        when type = 'bamboohr' and settings:timeOffPlugin:isEnabled::boolean = true
            then true
        when type = 'bamboohr' and settings:timeOffPlugin:isEnabled::boolean != true
            then false
        when type = 'roots'
            then true
    end as is_time_off_plugin_enabled,

    -- Timestamps
    created_at,
    updated_at,
    iff(
        _fivetran_deleted = true,
        coalesce(deleted_at,_fivetran_synced),
        null
    ) as deleted_at

--todo: add setup history

from {{ current_snapshot('deel_hr__integrations_snapshot') }}
