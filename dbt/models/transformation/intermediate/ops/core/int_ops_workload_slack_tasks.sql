-- int_ops_workload_slack_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

{% set team_mapping = {
        'HRX': 'HR Experience',
        'Payroll': 'Payroll Operations',
        'Payment Ops': 'Payment Operations',
        'GIX': 'Immigration & Mobility',
        'FinTech': 'FinTech Support',
        'Support': 'Customer Support & Services'
} %}

with stg_slack_urgent_requests as (
    select
        *,
        case -- create a mapping for urgent assist team name to match ops departments
            when contains(urgent_request_team, 'https') or urgent_request_team = 'Integrations'
                then null
            when contains(urgent_request_team, 'GSC')
                then 'Global Service Center'
            when contains(urgent_request_team, 'FinCrime')
                then 'FinCrime'
            {% for slack_team, ops_department in team_mapping.items() %}
                when urgent_request_team = '{{ slack_team }}'
                    then '{{ ops_department }}'
            {% endfor %}
            else urgent_request_team
        end as team_cleaned,
        datediff(second, urgent_request_created_at, urgent_request_resolved_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('urgent_request_created_at', 'urgent_request_resolved_at') }} as time_to_complete_business_seconds,
    from {{ ref('stg_google_sheets_deel__ops_urgent_requests') }}
),

final as (
    select
        -- IDs
        urgent_request_id::string as task_id,
        null as tool_assignee_id,
        null as deel_user_assignee_id,

        -- Strings
        'slack' as tool,
        'urgent_request_id' as task_id_type,
        team_cleaned as team,
        team_cleaned as operational_unit,
        'urgent_request' as task_type,
        urgent_request_root_cause as task_subtype,
        null as resolution_time_sla_name,
        null as processing_time_sla_name,
        null as assignee_email,
        null as tool_status,
        null as country_code,

        -- Numerics
        time_to_complete_calendar_seconds,
        time_to_complete_calendar_seconds as resolution_time_calendar_seconds, -- we only have TTC for slack requests, so this is applied to all metrics
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as resolution_time_business_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        null as resolution_time_sla_target_seconds,
        null as processing_time_sla_target_seconds,

        -- Timestamps
        urgent_request_created_at as started_at,
        urgent_request_resolved_at as completed_at,
        null as sla_target_at,

        -- Booleans
        null as is_resolution_time_sla_target_in_business_hours,
        null as is_processing_time_sla_target_in_business_hours,
        null as is_resolution_time_sla_breached,
        null as is_processing_time_sla_breached,
        null as is_on_time_completion_sla_breached,
        false as was_ai_involved,
        false as was_fully_ai_handled,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from stg_slack_urgent_requests

    where team_cleaned is not null
)

select *
from final

