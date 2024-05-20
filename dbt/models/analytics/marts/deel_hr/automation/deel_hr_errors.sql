-- deel_hr_workflows.sql

{{
config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

{% set error_mapping = {
    "(step.payload[slackIdEventFieldMap[slackEvent]] ?? []).map is not a function": "1 - Error",
    "A technical error occurred while creating the Jira issue": "1 - Error",
    "A technical error occurred while sending the Slack message": "1 - Error",
    "Cannot read properties of null (reading ''workEmail'')": "1 - Error",
    "Cannot read properties of undefined (reading ''payload'')": "1 - Error",
    "Condition returned false": "3 - Valid failure",
    "Error while creating assignment: Assignee profiles not found": "2 - Can be fixed by the user",
    "Error while creating assignment: No assignees were provided (hrisProfileAssignees OR clientProfileAssignees)": "2 - Can be fixed by the user",
    "Error while creating assignment: invalid input syntax for type integer: \"WORKER\"": "1 - Error",
    "Error while creating assignment: invalid input syntax for type integer: \"adam.shi@deel.com\"": "1 - Error",
    "Error while creating assignment: value too long for type character varying(1000)": "1 - Error",
    "Error while creating assignment: value too long for type character varying(120)": "1 - Error",
    "Failed to create JIRA issue, error: {\"errors\":[{\"message\":\"Integration could not be found\"}]}": "2 - Can be fixed by the user",
    "Failed to create JIRA issue, error: {\"errors\":[{\"message\":\"Value description is not present\"}]}": "1 - Error",
    "Failed to create JIRA issue, error: {\"errors\":[{\"message\":\"{}\"}]}": "1 - Error",
    "Failed to send a Slack message, error: [{\"data\":{\"errors\":[{\"message\":\"Integration not found\"}]}},\"code\":404]": "2 - Can be fixed by the user",
    "Failed to send a Slack message, error: [{\"data\":{\"errors\":[{\"message\":\"Operation not allowed\"}]}},\"code\":403]": "1 - Error",
    "Failed to send a Slack message, error: [{\"data\":{\"errors\":[{\"message\":\"channel_not_found\"}]}},\"code\":400]": "2 - Can be fixed by the user",
    "Failed to send a Slack message, error: {\"errors\":[{\"message\":\"Integration not found\"}]}": "2 - Can be fixed by the user",
    "Failed to send a Slack message, error: {\"errors\":[{\"message\":\"channel_not_found\"}]}": "2 - Can be fixed by the user",
    "Failed to send a Slack message, error: {\"errors\":[{\"message\":\"is_archived\"}]}": "2 - Can be fixed by the user",
    "Failed to send a Slack message, error: {\"errors\":[{\"message\":\"not_in_channel\"}]}": "2 - Can be fixed by the user",
    "Failed to send an email, error: Bucket name is required": "1 - Error",
    "Failed to send an email, error: Cannot read properties of undefined (reading ''endsWith'')": "1 - Error",
    "Failed to send an email, error: Mail request has invalid fields": "1 - Error",
    "Invalid HTML was provided": "1 - Error",
    "Missing required fields": "1 - Error",
    "No recipient provided": "1 - Error",
    "No recipients provided, we could not find these : Manager": "2 - Can be fixed by the user",
    "No recipients provided, we could not find these : Worker": "1 - Error",
    "No recipients provided, we could not find these : Worker''s Direct Manager": "2 - Can be fixed by the user",
    "No recipients provided, we could not find these : Worker''s TA": "2 - Can be fixed by the user",
    "No recipients provided, we could not find these : Workflow Creator": "2 - Can be fixed by the user",
    "No recipients provided, we could not find these": "2 - Can be fixed by the user",
    "Slack integration is missing and hence the Slack message couldn''t be sent": "2 - Can be fixed by the user",
    "Slack message couldn''t be sent because the configured Slack Channel could not be found.": "2 - Can be fixed by the user",
    "We could not fetch the latest data. Please contact the support.": "1 - Error",
    "no recipients provided": "2 - Can be fixed by the user",
    "typeCondition[comparisonOperator] is not a function": "1 - Error",
} %}


with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['step_histories.hris_workflow_step_history_id', 'histories.hris_workflow_execution_id']) }}
            as unique_key,
        workflows.hris_workflow_id,
        step_histories.hris_workflow_step_history_id,
        histories.hris_workflow_execution_id,
        organizations.name,
        organizations.organization_id,
        step_histories.error_message,
        case
            {% for message, category in error_mapping.items() %}
                when step_histories.error_message = '{{ message }}' and step_histories.status = upper('failed') then '{{ category }}'
            {% endfor %}
            when step_histories.status != upper('failed') then '0 - Success'
            else 'unknown error'
        end as error_category
    from {{ ref('stg_deel_public__hris_workflows') }} as workflows
        inner join {{ ref('stg_deel_public__organizations') }} as organizations
            on workflows.organization_id = organizations.organization_id
        inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as histories
            on workflows.hris_workflow_id = histories.hris_workflow_id
        inner join {{ ref('stg_deel_public__hris_workflow_step_histories') }} as step_histories
            on histories.hris_workflow_execution_id = step_histories.hris_workflow_history_id
    where step_histories.status = upper('failed')
)

select * from final
