-- int_deel_engage_deel_hq_goals

{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'goal_id',
    tags = ['daily', 'engage']
) }}

with goals as (
    select
        goal_id,
        path,
        title,
        created_by_hris_organization_user_id,
        goal_status_id,
        split_part(path, '.', 1) as split_goal_1,
        concat(split_part(path, '.', 1), '.', split_part(path, '.', 2)) as split_goal_2,
        concat(split_part(path, '.', 1), '.', split_part(path, '.', 2), '.', split_part(path, '.', 3)) as split_goal_3,
        concat(split_part(path, '.', 1), '.', split_part(path, '.', 2), '.', split_part(path, '.', 3), '.', split_part(path, '.', 4)) as split_goal_4,
        concat(
            split_part(path, '.', 1),
            '.',
            split_part(path, '.', 2),
            '.',
            split_part(path, '.', 3),
            '.',
            split_part(path, '.', 4),
            '.',
            split_part(path, '.', 5)
        ) as split_goal_5,
        concat(
            split_part(path, '.', 1),
            '.',
            split_part(path, '.', 2),
            '.',
            split_part(path, '.', 3),
            '.',
            split_part(path, '.', 4),
            '.',
            split_part(path, '.', 5),
            '.',
            split_part(path, '.', 6)
        ) as split_goal_6
    from {{ ref('stg_deel_hr_suite__goals') }}
    where
        organization_id = 3536 -- filtered to Deel HQ only
        and deleted_at is null -- only include active goals

),

final as (

    select
        g.goal_id,
        g.path,
        g.created_by_hris_organization_user_id,
        g.goal_status_id,
        goal_1.title as goal_1_title,
        goal_2.title as goal_2_title,
        goal_3.title as goal_3_title,
        goal_4.title as goal_4_title,
        goal_5.title as goal_5_title,
        goal_6.title as goal_6_title
    from goals as g
        left join {{ ref('stg_deel_hr_suite__goals') }} as goal_1
            on g.split_goal_1 = goal_1.path
        left join {{ ref('stg_deel_hr_suite__goals') }} as goal_2
            on g.split_goal_2 = goal_2.path
        left join {{ ref('stg_deel_hr_suite__goals') }} as goal_3
            on g.split_goal_3 = goal_3.path
        left join {{ ref('stg_deel_hr_suite__goals') }} as goal_4
            on g.split_goal_4 = goal_4.path
        left join {{ ref('stg_deel_hr_suite__goals') }} as goal_5
            on g.split_goal_5 = goal_5.path
        left join {{ ref('stg_deel_hr_suite__goals') }} as goal_6
            on g.split_goal_6 = goal_6.path

)

select *
from final
