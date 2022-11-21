{{ config(
    materialized = "table",
    schema = "product",
    tags = ["hourly", "product"]
) }}

with hr_int_distinct_id as (
    select distinct
        hr_integration_id,
        team_id
    from {{ active_snapshot('hr_employee_mappings_snapshot') }}
)

select
    p.profile_id,
    p.profile_type,
    org.organization_id,
    org.name as organization_name,
    i.hr_integration_id as onboarding_integration_id,
    --deprecated
    --i.service_id,
    i.type,
    i.status,
    i.creator_reference as reference,
    i.auth,
    i.settings,
    i.created_at,
    i.updated_at,
    i.deleted_at
from
    {{ active_snapshot('deel_hr__integrations_snapshot') }} as i
    left join hr_int_distinct_id as v
          on v.hr_integration_id = i.hr_integration_id
    left join {{ active_snapshot('profile_snapshot') }} as p
          on i.creator_reference = p.profile_id::varchar
    left join {{ active_snapshot('organization_profile_snapshot') }} as op
          on op.profile_id = p.profile_id
    left join {{ active_snapshot('organizations_snapshot') }} as org
          on org.organization_id = op.organization_id
where i.deleted_at is null
and i.type not in ('bamboohr', 'bamboohrgp')    -- in ('greenhouse', 'ashbyhq', 'hibob', 'lever')