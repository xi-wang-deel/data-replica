-- hris_workflow_actions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly'],
    )
}}

with final as (
    select
        ws.workflow_steps_id as workflow_action_id,
        wat.name as action_name,
        wat.description as action_description,
        wat.display_name as action_display_name,
        ws.next_step_id,
        ws.workflow_steps_oid as workflow_action_oid,
        ws.is_fully_defined,
        ws.hris_workflow_id,
        ws.payload,
        coalesce(lower(wat.name) = 'automate_payroll' and ws.payload['automatePayrollSubmit']::boolean, false) as is_automate_payroll_submit,
        coalesce(lower(wat.name) = 'automate_payroll' and ws.payload['automatePayrollApproval']::boolean, false) as is_automate_payroll_approval
    from
        {{ ref('stg_deel_public__hris_workflow_steps') }} as ws
        left join
            {{ ref('stg_deel_public__hris_workflow_action_types') }} as wat
            on ws.action = wat.workflow_action_types_id
)

select * from final
