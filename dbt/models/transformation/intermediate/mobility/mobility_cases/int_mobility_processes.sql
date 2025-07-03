-- int_mobility_processes

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'process_id',
    tags = ['hourly', 'mobility']
  )
}}

{% set statuses = dbt_utils.get_column_values(
        table=ref('int_mobility_process_stage_duration'),
        column='process_status_name',
        where="is_last_stage = false",
        default=['None']
) %}

with status_duration as (
    select
        process_id,
        {% for status in statuses %}
            sum(case when process_status_name = '{{ status }}' then minutes_in_status end) as minutes_in_{{ status }},
        {% endfor %}
        sum(minutes_in_status) as minutes_in_progress
    from {{ ref('int_mobility_process_stage_duration') }}
    where is_last_stage = false
    group by 1
),

first_strategy_status as (
-- we want to get the first time a process gets to the case strategy status, which is basically after receiving all the needed information
    select
        process_id,
        min(created_at) as first_case_strategy_at
    from {{ ref('int_mobility_process_stage_duration') }}
    where
        process_status_name not in ('INFORMATION_INTAKE', 'INTAKE_REVIEW', 'NEW')
        and is_last_stage = false
    group by 1
),

last_public_note as (
-- we get the last note added for the client to see, this will tell us the last time they were updated
    select
        process_id,
        created_at
    from {{ ref('stg_deel_mobility__notes') }}
    where note_type = 'EXTERNAL'
    qualify row_number() over (partition by process_id order by created_at desc) = 1
),

final as (
    select
        -- ids
        process.process_id,
        process.case_id,
        coalesce(
            process.active_agent_id,
            process.gm_agent_id,
            process.hrx_agent_id,
            process.csm_agent_id
        ) as agent_id,
        process.hrx_agent_id,
        process.gm_agent_id,
        process.csm_agent_id,
        coalesce(
            agent_prof.signature,
            gm_prof.signature,
            hrx_prof.signature,
            csm_prof.signature
        ) as agent,
        agent_manager.manager_name as agent_manager_name,
        hrx_prof.signature as hrx_agent,
        gm_prof.signature as gm_agent,
        deel_empl.manager_name as gm_agent_manager_name,
        csm_prof.signature as csm_agent,
        process.document_type_id,
        process.legal_entity_id,

        -- process status data
        updates.created_at as last_status_change_at,
        updates.created_by_id as last_status_changed_by_id,
        status.process_status_friendly_name as process_status_name,
        status.process_status_kind,
        status.process_status_order,
        contains(lower(status.process_status_kind), 'final') as is_closed,
        lower(status.process_status_friendly_name) = 'approved' as is_approved,
        lower(status.process_status_friendly_name) in ('rejected', 'declined') as is_rejected,

        -- other data
        types.process_type_friendly_name as process_type_name,
        process.rejection_reason,
        process.rejection_additional_details,
        process.rfe_deadline_date is not null as has_rfe,
        is_closed and process.updated_at < process.expected_completion_date as is_completed_before_eta,
        process.purpose,
        process.description,

        -- process status duration data
        {% for status in statuses %}
            status_duration.minutes_in_{{ status }},
        {% endfor %}

        -- dates & times
        process.expected_completion_date,
        process.rfe_deadline_date,
        fss.first_case_strategy_at,
        process.deleted_at,
        process.created_at,
        process.updated_at,
        lpn.created_at as last_external_note_created_at,
        case when is_closed then process.updated_at end as closed_at,
        status_duration.minutes_in_progress

    from {{ ref('stg_deel_mobility__processes') }} as process
        left join {{ ref('stg_deel_mobility__process_types') }} as types
            on process.process_type_id = types.process_type_id
        left join {{ ref('stg_deel_mobility__process_status_updates') }} as updates
            on process.last_process_status_update_id = updates.process_status_update_id
        left join {{ ref('stg_deel_mobility__process_statuses') }} as status
            on updates.process_status_id = status.process_status_id
        left join status_duration
            on process.process_id = status_duration.process_id
        left join {{ ref('stg_deel_public__profile') }} as hrx_prof
            on process.hrx_agent_id = hrx_prof.profile_uuid
        left join {{ ref('stg_deel_public__profile') }} as gm_prof
            on process.gm_agent_id = gm_prof.profile_uuid
        left join {{ ref('stg_deel_public__profile') }} as agent_prof
            on process.active_agent_id = agent_prof.profile_uuid
        left join {{ ref('stg_deel_public__profile') }} as csm_prof
            on process.csm_agent_id = csm_prof.profile_uuid
        left join first_strategy_status as fss
            on process.process_id = fss.process_id
        left join last_public_note as lpn
            on process.process_id = lpn.process_id
        left join {{ ref('int_deel_employees') }} as deel_empl
            on gm_prof.user_id = deel_empl.deel_user_id
        left join {{ ref('int_deel_employees') }} as agent_manager
            on
                coalesce(
                    agent_prof.user_id,
                    gm_prof.user_id,
                    hrx_prof.user_id,
                    csm_prof.user_id
                ) = agent_manager.deel_user_id

)

select * from final
