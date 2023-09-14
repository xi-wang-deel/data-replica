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
        parse_json(replace(project_account::variant, 'None', 'null')) as account_parsed,
        parse_json(replace(project_status::variant, 'None', 'null')) as project_status_parsed,
        parse_json(replace(project_category::variant, 'None', 'null')) as project_category_parsed
    from {{ ref('vitally_api_projects_active_or_archived') }}
),

final as (
    select
        -- IDs
        project_id,
        account_parsed['externalId']::int as organization_id,
        traits_parsed['vitally.custom.entityId']::int as project_entity_id,
        owned_by_vitally_user_id as project_owner_id,
        project_category_id as project_category_id,
        project_status_id as project_status_id,
        'https://deel.vitally.io/work/team/projects/' || project_id as project_vitally_link,

        -- Strings
        project_name,
        project_status_parsed['name']::varchar as project_status_name,
        trim(regexp_replace(project_category_parsed['name']::varchar, '[^[:ascii:]]')) as project_category_name, -- remove emojis from the project name
        traits_parsed['vitally.custom.gp']::varchar as project_country_name,

        -- Numerics
        duration_in_days as project_duration_in_days,
        traits_parsed['vitally.custom.onboarded']::int as project_employees_onboarded,

        -- Dates
        target_start_date::date as project_target_start_date,
        actual_start_date::date as project_actual_start_date,
        actual_completion_date::date as project_actual_completion_date,
        target_completion_date::date as project_target_completion_date,
        traits_parsed['vitally.custom.gpDate']::date as project_planned_go_live_date,
        traits_parsed['vitally.custom.actualGoLiveDate']::date as project_actual_go_live_date,

        -- Booleans -- positioned after date fields, due to aliasing of extracted fields
        project_actual_completion_date is not null as is_project_completed,
        project_planned_go_live_date is not null as is_project_planned_go_live_set,
        project_actual_go_live_date is not null as is_project_actual_go_live_set,
        project_actual_go_live_date <= project_planned_go_live_date as is_project_actual_go_live_by_planned_go_live,
        project_status_name = 'Cancelled' as is_project_abandoned,
        project_status_name = 'On Track' as is_project_active,
        dayofweek(current_date) not in (0,7) as is_current_date_weekday,

        -- Timestamps
        created_at as project_created_at,
        updated_at as project_updated_at

    from projects_parsed
    where archived_at is null

)

select *
from final
