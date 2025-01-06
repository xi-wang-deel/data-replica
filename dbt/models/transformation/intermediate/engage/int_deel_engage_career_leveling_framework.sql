-- int_deel_engage_career_leveling_framework.sql

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        rcl.role_card_level_id::varchar as role_card_level_id,
        rc.company_id,
        rcl.role_card_level_title as career_level_name,
        rcl.created_at as career_level_created_at,
        clfl.career_leveling_structure_name,
        clfl.created_at as career_leveling_structure_created_at,
        clfl.career_leveling_structure_type
    from {{ ref('stg_deel_engage__role_card_levels') }} as rcl
        left join {{ ref('stg_deel_engage__career_leveling_framework_levels') }} as clfl
            on rcl.career_leveling_framework_level_id = clfl.career_leveling_framework_level_id
        left join {{ ref('stg_deel_engage__role_cards') }} as rc
            on rcl.role_card_id = rc.role_card_id
)

select * from final
