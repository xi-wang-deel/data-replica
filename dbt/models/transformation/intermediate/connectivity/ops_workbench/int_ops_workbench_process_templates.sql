-- int_ops_workbench_process_templates.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
) }}

with templates as (

    select
        process_template_id,
        ops_team_id,
        process_template_name,
        template_internal_description,
        process_template_created_at,
        process_template_updated_at
    from {{ ref('stg_deel_ops_workbench__process_templates') }}

),

processes as (

    select *
    from {{ ref('stg_deel_ops_workbench__processes') }}

),

teams as (

    select
        ops_team_id,
        team_name
    from {{ ref('stg_deel_ops_workbench__ops_teams') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['templates.process_template_id', 'processes.process_id']) }} as unique_key,
        templates.process_template_id,
        processes.process_id,
        templates.ops_team_id,
        processes.ops_owner_user_id,
        processes.started_ops_user_id,
        processes.organization_id,
        processes.worker_hris_profile_id,

        templates.process_template_name,
        templates.template_internal_description,
        processes.process_name,
        processes.process_status,
        processes.process_url,
        processes.process_internal_description,
        processes.process_country,

        teams.team_name,

        iff(processes.process_id is not null, true, false) as is_template_used,
        processes.is_process_completed,
        processes.is_process_sla_breached,

        processes.process_started_at,
        processes.process_estimated_due_at,
        processes.process_completed_at,
        processes.process_created_at,
        processes.process_updated_at,
        templates.process_template_created_at,
        templates.process_template_updated_at

    from templates
        left join processes on templates.process_template_id = processes.process_template_id
        left join teams on templates.ops_team_id = teams.ops_team_id

)

select *
from final
