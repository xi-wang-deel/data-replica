-- int_integrations_used_in_workflows.sql

{{
  config(
    materialized = 'table',
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

-- DEPRECATED, DO NOT USE!

-- hr workflow actions for Slack and Jira
with hr_workflow_actions as (

    select
        hris_workflow_id,
        case action_name
            when 'SEND_SLACK_MESSAGE' then 'slack'
            when 'CREATE_JIRA_ISSUE' then 'jira'
        end as integration_name

    from {{ ref('deel_hr_hris_workflow_actions') }}
    where action_name in ('CREATE_JIRA_ISSUE', 'SEND_SLACK_MESSAGE')

),

-- organizations using HR workflow actions
final as (

    select
        workflows.organization_id,
        actions.integration_name,
        workflows.is_active = true as is_org_using_workflow,
        workflows.created_at as workflow_created_at,
        iff(workflows.is_active = false, workflows.last_triggered_at, null) as workflow_deactivated_at

    from {{ ref('deel_hr_workflows') }} as workflows
        inner join hr_workflow_actions as actions
            on workflows.hris_workflow_id = actions.hris_workflow_id
    qualify row_number() over (partition by workflows.organization_id, actions.integration_name order by workflows.created_at desc) = 1

)

select * from final
