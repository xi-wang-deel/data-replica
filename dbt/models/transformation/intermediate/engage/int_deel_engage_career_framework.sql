-- int_deel_engage_career_framework.sql

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        rc.role_card_id::varchar as role_card_id,
        rc.company_id,
        rc.title as career_path_name,
        rc.created_at as career_path_created_at,
        rcg.role_card_group_name as career_framework_name,
        rcg.role_card_group_id::varchar as role_card_group_id,
        rcg.created_at as career_framework_created_at,
        clf.career_leveling_framework_name as career_leveling_structure_name,
        clf.created_at as career_leveling_structure_created_at
    from {{ ref('stg_deel_engage__role_cards') }} as rc
        left join {{ ref('stg_deel_engage__role_card_groups') }} as rcg
            on rc.role_card_group_id = rcg.role_card_group_id
        left join {{ ref('stg_deel_engage__career_leveling_frameworks') }} as clf
            on rc.career_leveling_framework_id = clf.career_leveling_framework_id
)

select * from final
