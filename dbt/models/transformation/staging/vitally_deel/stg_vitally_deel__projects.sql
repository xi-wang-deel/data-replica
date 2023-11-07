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
        dayofweek(current_date) not in (0, 7) as is_current_date_weekday,

        -- Timestamps
        created_at as project_created_at,
        updated_at as project_updated_at

    from projects_parsed
    where
        archived_at is null
        and account_parsed['externalId']::text not in ( -- removing ignored/deleted accounts
            '84539', -- account_id: 56b7fdbe-01d3-4edd-a939-d44ccb2938f2
            '82065', -- account_id: bcaab801-b2cb-4405-8eb5-27d29ad2ebcf
            '81855', -- account_id: 6939e277-dae8-4eae-8146-13e47e6da103
            '74935', -- account_id: 89678564-c719-4834-b204-49e0e665765e
            '57214', -- account_id: 01e28171-58b9-45f6-80c2-0bd866d19f15
            '35425', -- account_id: 10bcf189-fc6a-4cad-8508-3dbc8bf19c5c
            '32655', -- account_id: 0d4c9ce5-ba48-455c-bb9f-9e85cf0fa040
            '8403', -- account_id: a9fc6514-2f8c-4a5e-85b1-61254e0bef81
            '5489', -- account_id: 5536b00b-ed67-4af7-b1bb-6c70254c64ab & 5586c1a1-bd78-427f-8314-fbdc5a5922eb
            '23993' -- account_id: '20706f29-9893-487d-825f-f9a58d94ef6d'
        )
)

select *
from final
