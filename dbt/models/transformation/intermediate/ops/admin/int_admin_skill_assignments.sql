-- int_admin_skill_assignments.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['bi_daily']
) }}

with profile_skills as (

    select
        admin_profile_skill_id,
        admin_profile_id,
        skill_id,
        skill_option_id,
        profile_skill_created_at as profile_skill_assigned_at,
        profile_skill_updated_at
    from {{ ref('stg_deel_public__admin_profile_skills') }}

),

skills as (

    select
        skill_id,
        skill_group_id,
        skill_name,
        skill_type,
        skill_description
    from {{ ref('stg_deel_public__skills') }}

),

skill_groups as (

    select
        skill_group_id,
        skill_group_name
    from {{ ref('stg_deel_public__skill_groups') }}

),

skill_options as (

    select
        skill_option_id,
        skill_option_name
    from {{ ref('stg_deel_public__skill_options') }}

),

final as (

    select
        profile_skills.admin_profile_skill_id,
        profile_skills.admin_profile_id,
        profile_skills.skill_id,
        profile_skills.skill_option_id,

        skills.skill_name,
        skills.skill_type,
        skills.skill_description,
        skill_groups.skill_group_name,
        skill_options.skill_option_name,

        profile_skills.profile_skill_assigned_at,
        profile_skills.profile_skill_updated_at
    from profile_skills
        inner join skills
            on profile_skills.skill_id = skills.skill_id
        inner join skill_groups
            on skills.skill_group_id = skill_groups.skill_group_id
        left join skill_options  -- skill options can be null in profile_skills
            on profile_skills.skill_option_id = skill_options.skill_option_id

)

select *
from final
