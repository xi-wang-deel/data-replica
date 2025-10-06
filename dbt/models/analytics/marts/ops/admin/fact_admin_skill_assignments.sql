-- fact_admin_skill_assignments.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['bi_daily']
) }}

with final as (

    select
        admin_profile_skill_id,
        admin_profile_id,
        skill_id,
        skill_option_id,

        skill_name,
        skill_type,
        skill_description,
        skill_group_name,
        skill_option_name,

        profile_skill_assigned_at,
        profile_skill_updated_at

    from {{ ref('int_admin_skill_assignments') }}

)

select *
from final
