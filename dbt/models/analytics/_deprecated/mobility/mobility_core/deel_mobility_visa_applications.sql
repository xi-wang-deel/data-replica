-- deel_mobility_visa_applications.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}

-- possible application statuses
{% set event_log_status_values = dbt_utils.get_column_values(
        table=ref('stg_deel_mobility__event_log'),
        column='details:status::string',
        default=['None']
) %}

-- possible application statuses
{% set application_status_values = [
    'APPLICATION_PREPARATION', 'BACKLOG', 'DONE', 'AWAITING_APPLICANT',
    'WITH_AUTHORITIES', 'DOCUMENT_REVIEW', 'LOCAL_PROCEDURES', 'CANCELLED'
] %}

with visa_immigration_assessment_applications as (
    select
        assessments.applicant_id,
        assessments.company_id,
        assessments.contract_id,
        assessments.created_at as assess_created_at,
        assessments.id,
        applications.visa_application_id,
        applications.agent_id,
        applications.status,
        applications.created_at,
        applications.updated_at
    from {{ ref("stg_deel_mobility__applications") }} as applications
        inner join {{ ref("stg_deel_mobility__visa_immigration_assessments") }} as assessments
            on applications.visa_immigration_assessment_id = assessments.id
),

hours_to_complete_application as (
    select
        id,
        status,
        dbt_valid_from,
        dbt_valid_to,
        timestampdiff(
            hour,
            first_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc),
            last_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc)
        ) as hours_to_process_visa_application
    from {{ ref('deel_mobility__applications_snapshot') }}
),

hours_to_complete_final as (
    select
        id,
        min(dbt_valid_from) as visa_application_decision_date,
        max(hours_to_process_visa_application) as hours_to_process_visa_application
    from hours_to_complete_application
    where
        status in ('DONE', 'CANCELLED')
    group by 1
),

int_application_sd as (
    select
        id,
        status,
        hours_to_process
    from {{ ref('int_deel_mobility__application_stage_duration') }}
),

-- The pivot_via_stage_duration cte aggregates the maximum hours spent at each stage per application id
pivot_application_stage_duration as (
    select
        id,
        {% for status in application_status_values %}
            coalesce(max({{ status | lower }}), 0) as hours_in_{{ status | lower }},
        {% endfor %}
        {% for status in application_status_values %}
            {% if loop.index > 1 %} + {% endif %}hours_in_{{ status | lower }}
        {% endfor %}
            as total_hours_to_process_application
    from int_application_sd
        pivot (
            sum(hours_to_process) for
            status in (
                {% for status in application_status_values %}
                    '{{ status }}'{% if not loop.last %}, {% endif %}
                {% endfor %}
            )
        ) as cols (
            id,
            {% for status in application_status_values %}
                {{ status | lower }}{% if not loop.last %}, {% endif %}
            {% endfor %}
        )
    group by 1
),


timestamp_cte as (
    select *
    from {{ ref('int_deel_mobility__application_status_timestamps') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['assessment_applications.visa_application_id', 'public_contracts.contract_id']) }} as unique_key,
        assessment_applications.visa_application_id,
        assessment_applications.applicant_id,
        assessment_applications.agent_id,
        agent_p.profile_id as agent_profile_id,
        assessment_applications.assess_created_at,
        eor_contracts.eor_contract_id,
        public_contracts.contract_id,
        contracts.contract_oid,
        companies.company_name,
        assessment_applications.status,
        eor_contracts.employment_country,
        hours_to_complete.hours_to_process_visa_application,
        hours_to_complete.visa_application_decision_date,
        assessment_applications.created_at,
        assessment_applications.updated_at,
        stage_duration.total_hours_to_process_application,
        {% for status in application_status_values %}
            stage_duration.hours_in_{{ status | lower }},
        {% endfor %}
        {% for status in event_log_status_values %}
            timestamps.{{ status | lower }}_first_timestamp,
            timestamps.{{ status | lower }}_last_timestamp,
        {% endfor %}
        round(datediff(minutes, assessment_applications.assess_created_at, timestamps.in_progress_first_timestamp) / 60, 1) as hours_to_first_response
    from
        visa_immigration_assessment_applications as assessment_applications
        left join pivot_application_stage_duration as stage_duration
            on assessment_applications.visa_application_id = stage_duration.id
        left join hours_to_complete_final as hours_to_complete
            on assessment_applications.visa_application_id = hours_to_complete.id
        left join {{ ref('stg_deel_mobility__companies') }} as companies
            on assessment_applications.company_id = companies.company_id
        left join {{ ref('stg_deel_mobility__contracts') }} as contracts
            on assessment_applications.contract_id = contracts.id
        left join {{ ref('stg_deel_public__contract') }} as public_contracts
            on contracts.contract_oid = public_contracts.contract_oid
        left join {{ ref('int_eor_contracts') }} as eor_contracts
            on public_contracts.contract_id = eor_contracts.contract_id
        left join timestamp_cte as timestamps
            on assessment_applications.id = timestamps.ticket_id
        left join {{ ref('stg_deel_mobility__agents') }} as agent
            on agent.agent_id = assessment_applications.agent_id
        left join {{ ref('stg_deel_mobility__profiles') }} as agent_p
            on agent_p.id = agent.profile_id
)

select * from final
