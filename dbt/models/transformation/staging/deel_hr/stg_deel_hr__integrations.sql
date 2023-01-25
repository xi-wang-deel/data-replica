{{ config(
    materialized = "view",
    schema = "deel_hr",
    tags = ["hourly", "transform"]
) }}

with integration_activation as (
    select
        hr_integration_id,
        updated_at as activated_at
    from {{ ref('deel_hr__integrations_snapshot') }}
    -- reliable data from Dec22 when the snapshot was setup
    where status = 'ready' and created_at >= '2022-12-01'
    qualify rank() over (partition by hr_integration_id order by dbt_valid_from asc) = 1
),

final as (
    select
        -- Primary Key
        current_snapshot.hr_integration_id as integration_id,

        -- Foreign Keys
        current_snapshot.creator_reference as creator_profile_id,
        current_snapshot.organizationreference as organization_id,

        -- Strings
        current_snapshot.type,
        current_snapshot.status,
        case
            when current_snapshot.type in ('bamboohr', 'bamboohrgp', 'hibob', 'workday', 'roots')
                then 'hris'
            when current_snapshot.type in ('lever', 'greenhouse', 'ashbyhq', 'workable')
                then 'ats'
            when current_snapshot.type in ('expensify')
                then 'expense management'
            when current_snapshot.type in ('slack')
                then 'company communications'
        end as category,

        -- Booleans
        case
            when current_snapshot.type = 'bamboohr' and current_snapshot.settings:timeOffPlugin:isEnabled::boolean = true
                then true
            when current_snapshot.type = 'bamboohr' and current_snapshot.settings:timeOffPlugin:isEnabled::boolean != true
                then false
            when current_snapshot.type = 'roots'
                then true
        end as is_time_off_plugin_enabled,

        -- Timestamps
        current_snapshot.created_at,
        current_snapshot.updated_at,
        iff(
            current_snapshot._fivetran_deleted = true,
            coalesce(current_snapshot.deleted_at,current_snapshot._fivetran_synced),
            null
        ) as deleted_at,
        integration_activation.activated_at

    from {{ current_snapshot('deel_hr__integrations_snapshot') }} current_snapshot
    left join integration_activation
        on current_snapshot.hr_integration_id = integration_activation.hr_integration_id
)

select *
from final
