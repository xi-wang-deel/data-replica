-- fact_ops_workbench_process_templates.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops_workbench',
    tags = ['hourly']
) }}

with final as (

    select
        unique_key,
        process_template_id,
        process_id,
        ops_team_id,
        ops_owner_user_id,
        organization_id,
        worker_hris_profile_id,

        process_template_name,
        template_internal_description,
        process_name,
        process_status,
        process_internal_description,
        process_country,
        team_name,

        is_template_used,

        process_started_at,
        process_estimated_due_at,
        process_created_at,
        process_updated_at,
        process_template_created_at,
        process_template_updated_at

    from {{ ref('int_ops_workbench_process_templates') }}

)

select *
from final
