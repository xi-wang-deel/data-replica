-- deel_mobility_processes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_id',
    tags = ['hourly']
  )
}}

{% set statuses = ['IN_REVIEW',	'AWAITING_DOCUMENTS', 'APPLICATION_PREPARATION',
    'DOCUMENT_REVIEW', 'AWAITING_APPLICANT', 'NEW', 'ELIGIBLE', 'AWAITING_INFORMATION', 'LOCAL_PROCEDURES', 'WITH_AUTHORITIES'] %}

with status_duration as (
    select
        process_id,
        {% for status in statuses %}
            sum(case when process_status_name = '{{ status }}' then minutes_in_status end) as minutes_in_{{ status }},
        {% endfor %}
        sum(minutes_in_status) as minutes_in_progress
    from
        {{ ref('int_deel_mobility__process_stage_duration') }}
    where
        is_last_stage = false
    group by
        1
),

final as (
    select
        -- ids
        process.process_id,
        process.case_id,
        process.agent_id,
        process.hrx_agent_id,
        process.gm_agent_id,
        process.csm_agent_id,

        -- other data
        types.process_type_name,
        process.rejection_reason,
        process.rejection_additional_details,

        -- process status data
        updates.updated_at as last_status_change_at,
        updates.created_by_id as last_status_changed_by_id,
        status.process_status_name,
        status.process_status_kind,
        contains(lower(status.process_status_kind), 'final') as is_closed,

        -- process status duration data
        status_duration.minutes_in_in_review,
        status_duration.minutes_in_awaiting_documents,
        status_duration.minutes_in_application_preparation,
        status_duration.minutes_in_document_review,
        status_duration.minutes_in_awaiting_applicant,
        status_duration.minutes_in_new,
        status_duration.minutes_in_eligible,
        status_duration.minutes_in_awaiting_information,
        status_duration.minutes_in_local_procedures,
        status_duration.minutes_in_with_authorities,

        -- dates & times
        process.expected_completion_date,
        process.created_at,
        process.updated_at,
        iff(is_closed, updates.updated_at, null) as closed_at,
        datediff('minutes', process.created_at, coalesce(closed_at, current_timestamp())) as minutes_in_progress

    from
        {{ ref('stg_deel_mobility__processes') }} as process
        left join {{ ref('stg_deel_mobility__process_types') }} as types
            on process.process_type_id = types.process_type_id
        left join {{ ref('stg_deel_mobility__process_status_updates') }} as updates
            on process.last_process_status_update_id = updates.process_status_update_id
        left join {{ ref('stg_deel_mobility__process_statuses') }} as status
            on updates.process_status_id = status.process_status_id
        left join status_duration
            on process.process_id = status_duration.process_id
)

select *
from
    final
