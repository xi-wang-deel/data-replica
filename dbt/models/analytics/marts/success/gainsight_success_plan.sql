-- gainsight_success_plan.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with success_plan as (
    select *
    from {{ ref('stg_gainsight_deel__success_plan') }}
),

success_plan_picklist as (
    select *
    from {{ ref('stg_gainsight_deel__da_picklist') }}
    where category like 'success_plan_%'
),

call_to_action_latest as ( -- for each success plan get the latest non completed call to action i.e. objective
    select distinct
        success_plan_id,
        due_date,
        cta_name
    from {{ ref('gainsight_call_to_action') }}
    where cta_status in ('Work In Progress', 'New')
    qualify row_number() over (partition by success_plan_id order by due_date, cta_name) = 1
),

final as (
    select
        -- IDs
        success_plan.success_plan_id,
        success_plan.creator_id,
        success_plan.owner_id,
        success_plan.success_plan_type_id,
        success_plan.company_id,
        success_plan.status_id,
        success_plan.entity_id,

        -- Strings
        success_plan.success_plan_name,
        success_plan.success_plan_country,
        success_plan_type.picklist_name as success_plan_type,
        success_plan_status.picklist_name as success_plan_status,
        call_to_action.cta_name as current_status,
        success_plan.entity_name,
        success_plan.success_plan_url,
        success_plan.prmpim_email,
        success_plan.prm_1_email,
        success_plan.prm_2_email,
        success_plan.pim_1_email,
        success_plan.pim_2_email,

        -- Numbers
        success_plan.closed_won_objective_count,
        success_plan.open_objective_count,
        success_plan.closed_lost_objective_count,
        success_plan.open_task_count,
        success_plan.total_objective_count,
        success_plan.closed_task_count,
        success_plan.employees_onboarded_gp,
        success_plan.employees_onboarded_eor,
        success_plan.employees_onboarded_hris,
        success_plan.employees_onboarded_ics,
        success_plan.employees_onboarded_shield,
        success_plan.employees_onboarded_peo,
        success_plan.employees_onboarded_usp,
        success_plan.percent_complete,

        -- Booleans
        success_plan.is_overdue,

        -- Timestamps
        success_plan.start_date,
        success_plan.due_date,
        success_plan.created_date,
        success_plan.closed_date,
        success_plan.actual_go_live_date,
        success_plan.planned_go_live_date,

        -- Timestamps
        success_plan.created_at,
        success_plan.updated_at,
        success_plan._fivetran_synced

    from
        success_plan
        left join success_plan_picklist as success_plan_status
            on success_plan.status_id = success_plan_status.picklist_id
        left join success_plan_picklist as success_plan_type
            on success_plan.success_plan_type_id = success_plan_type.picklist_id
        left join call_to_action_latest as call_to_action
            on success_plan.success_plan_id = call_to_action.success_plan_id
)

select *
from final
