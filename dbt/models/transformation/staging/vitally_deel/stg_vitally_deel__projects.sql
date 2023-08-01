-- stg_vitally_deel__projects.sql

{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly']
  )
}}

with projects_parsed as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_parsed,
        parse_json(replace(account::variant, 'None', 'null')) as account_parsed,
        parse_json(replace(projectstatus::variant, 'None', 'null')) as project_status_parsed,
        parse_json(replace(projectcategory::variant, 'None', 'null')) as project_category_parsed
    from {{ source('api', 'vitally_api_projects') }}
),

final as (
    select
        -- IDs
        id as project_id,
        account_parsed['externalId']::int as organization_id,
        traits_parsed['vitally.custom.entityId']::int as project_entity_id,
        ownedbyvitallyuserid as project_owner_id,
        projectcategoryid as project_category_id,
        projectstatusid as project_status_id,
        'https://deel.vitally.io/work/team/projects/' || project_id as project_vitally_link,

        -- Strings
        name as project_name,
        project_status_parsed['name']::varchar as project_status,
        project_category_parsed['name']::varchar as project_category_name,
        traits_parsed['vitally.custom.gp']::varchar as project_country_name,

        -- Numerics
        durationindays as duration_in_days,
        traits_parsed['vitally.custom.onboarded']::int as employees_onboarded,

        -- Dates
        replace(targetstartdate, '', null)::date as target_start_date,
        replace(actualstartdate, '', null)::date as actual_start_date,
        replace(actualcompletiondate, '', null)::date as actual_completion_date,
        replace(targetcompletiondate, '', null)::date as target_completion_date,
        traits_parsed['vitally.custom.gpDate']::date as planned_go_live_date,
        traits_parsed['vitally.custom.actualGoLiveDate']::date as actual_go_live_date,

        -- Booleans -- positioned after date fields, due to aliasing of extracted fields
        actual_completion_date is not null as is_project_completed,
        planned_go_live_date is not null as is_project_planned,
        actual_go_live_date is not null as is_project_go_live,
        actual_go_live_date <= planned_go_live_date as is_project_go_live_by_pgl,
        project_status = 'Cancelled' as is_project_abandoned,
        project_status = 'On Track' as is_project_active,

        -- Timestamps
        createdat::timestamp as project_created_at

    from projects_parsed
)

select *
from final
