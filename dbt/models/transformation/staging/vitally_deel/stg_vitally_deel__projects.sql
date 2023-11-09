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
            '23993', -- account_id: 20706f29-9893-487d-825f-f9a58d94ef6d
            '71863', -- account_id: e4a78efa-cd42-47c8-baae-1078b2ddb214
            '3536', -- account_id: 6bd91712-b23b-4ee7-8322-42460fa0320a
            '4674', -- account_id: f79b7c1c-e2d4-4122-8484-2ddb4b8f1d6a
            '26737', -- account_id: c55edca3-3886-4b1a-9c08-f27a231156cf
            '74935', -- account_id: 89678564-c719-4834-b204-49e0e665765e
            '50836', -- account_id: 2640376c-2e27-497e-90ab-153d8e9d3acc
            '10504', -- account_id: 67bb79b3-2843-4d0a-81ce-ac6309b3752b
            '82065', -- account_id: bcaab801-b2cb-4405-8eb5-27d29ad2ebcf
            '17757', -- account_id: f37c5e5c-2633-4075-afb3-e3f71d782367
            '32655', -- account_id: 0d4c9ce5-ba48-455c-bb9f-9e85cf0fa040
            '5295', -- account_id: 0ee433b0-7605-4f3f-b3a2-73408c95b8f3
            '49006', -- account_id: 9ad55104-d5dc-4c25-9c01-c2e4cb509f00
            '35425', -- account_id: 10bcf189-fc6a-4cad-8508-3dbc8bf19c5c
            '44427', -- account_id: ab40b58a-e6d4-49cc-97f8-9956fb52949a
            '44205', -- account_id: 0f67b958-14d6-4782-9dd2-2ba09c257ab4
            '11846', -- account_id: 62638278-e3d1-4611-a37e-c4ac4be3924a
            '49718', -- account_id: 3fbae403-05e8-4ec7-843e-bf0360872005
            '13036', -- account_id: aa559f40-caf5-4642-a1f4-7ed559e318f4
            '53080', -- account_id: 374e9314-7fd7-475d-a5a7-60656dfa3ac4
            '4247', -- account_id: b3dd99f2-5ee4-45da-9a41-fc7148455a80
            '70941', -- account_id: ca2df484-3463-4d3c-a7cc-dd45d146d11b
            '47755', -- account_id: 38887731-ba21-4792-b5e0-f1da52d34bbd
            '43047', -- account_id: f237716d-1ba8-42fa-8862-2a68da319928
            '12763', -- account_id: bbf836c5-7963-455f-bd37-61af386baa96
            '25257', -- account_id: 07019902-827c-4fa8-83dd-d06a510fac28
            '61869', -- account_id: a822593a-b042-475b-90e1-db60d2186884
            '48107', -- account_id: d3e63add-7b48-4c20-9b17-0fc613a6b344
            '38304', -- account_id: 5b7ef13e-114a-4316-852b-dd0b76fda384
            '37185', -- account_id: d83589c1-56c0-4ccd-99f4-24c3f85ebedd
            '10782', -- account_id: 2f4416a8-25a0-415f-9c9c-01623fd23913
            '68558', -- account_id: 8557b13f-78d6-4f7d-9795-6e8698624b28
            '32454', -- account_id: e2f4f0c9-20e6-4dd5-bef6-428ae045ff24
            '37780', -- account_id: 523f4c44-cae5-42a2-917b-7c698d6f3453
            '47146', -- account_id: a8ab4669-b9b6-4b36-9980-059e388fc09d
            '37204' -- account_id: 17358d11-cbb0-4817-9a8a-59079b36a4a4
        )
)

select *
from final
