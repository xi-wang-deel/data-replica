{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}

with base as (
    select
    escalated_at,
    message,
    case
        when message ilike '%SLA Breached%' then split_part(message, 'Request', 1)
        else message
    end as test
    from
    {{ source('api','service_desk_escalations') }}
)

select
   escalated_at,
   --message,
   case
       when test ilike '%Ticket: O%' then rpad(split_part(test,'Ticket: ',2),10)
       else split_part(split_part(right(replace(replace(replace(replace(test,'?','>'),'.','>'),'%','>'),'#','>'), charindex('/', reverse(test)) - 1),'>',1),'Request',1)
    end as jira_issue_key
from
    base
