-- int_ops_workload_workbench_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

{% set get_wb_task_mapping %}
     select
        process_join_key,
        trim(workbench_task_filter) as task_type_name,
        trim(workbench_team) as workbench_team_name,
        workbench_comparison_type,
        operational_unit,
        is_workbench_assignee_required,
        effective_from,
        effective_to,
        team
     from {{ ref('stg_google_sheets_deel__ops_process_changelog') }}
     where tool = 'workbench'
{% endset %}

{% set task_mapping_logic = run_query(get_wb_task_mapping) %}
{% if execute %}
    {% set task_mapping = task_mapping_logic.rows.values() %}
{% else %}
    {% set task_mapping = [] %}
{% endif %}

with int_workbench_tasks as (
    select
        tasks.*,
        tasks.due_at as sla_target_at,
        (tasks.assignee_id is not null) as has_assignee_id,
        case
            when tasks.team_name = 'PaymentOps'
                then 'FinTech'
            when tasks.team_name like 'FinTech Support%'
                then 'FinTech'
            else trim(tasks.team_name)
        end as team_name_cleaned,
        lower(replace(tasks.task_type_name, ' ', '_')) as task_type_name_cleaned,
        iff(tasks.is_task_completed, coalesce(tasks.sla_paused_at, tasks.completed_at), null) as resolution_time_end_at,
        coalesce(tasks.sla_started_at, least(tasks.moved_to_do_at, tasks.moved_in_progress_at), tasks.created_at) as resolution_time_start_at,
        datediff(second, tasks.created_at, resolution_time_end_at) as time_to_complete_calendar_seconds,
        datediff(second, resolution_time_start_at, resolution_time_end_at) as resolution_time_calendar_seconds,
        resolution_time_calendar_seconds - coalesce(tasks.time_paused_seconds, 0) as processing_time_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('resolution_time_start_at', 'resolution_time_end_at') }} as resolution_time_business_seconds,
        resolution_time_business_seconds - coalesce(time_paused_business_seconds, 0) as processing_time_business_seconds,
        null as resolution_time_sla_target_seconds, -- request to have TPT as the default SLA for all tasks
        sla_time_seconds_historic as processing_time_sla_target_seconds,
        iff(resolution_time_sla_target_seconds is not null, is_sla_in_business_hours, null) as is_resolution_time_sla_target_in_business_hours,
        iff(processing_time_sla_target_seconds is not null, is_sla_in_business_hours, null) as is_processing_time_sla_target_in_business_hours
    from {{ ref('int_ops_workbench_tasks') }} as tasks
),

int_process_steps as (
    select
        processes.process_id,
        processes.team_name,
        processes.process_template_name,
        processes.process_status,
        processes.process_started_at,
        processes.process_completed_at,
        processes.is_process_sla_breached,
        processes.process_estimated_due_at,
        max_by(tasks.assignee_id, case when tasks.assignee_id is not null then tasks.updated_at end) as assignee_id,
        max_by(tasks.assignee_user_id, case when tasks.assignee_id is not null then tasks.updated_at end) as assignee_user_id,
        max_by(tasks.assignee_email, case when tasks.assignee_id is not null then tasks.updated_at end) as assignee_email,
        datediff(second, processes.process_started_at, processes.process_completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('processes.process_started_at', 'processes.process_completed_at') }} as time_to_complete_business_seconds,
        sum(tasks.processing_time_calendar_seconds) as process_processing_time_calendar_seconds,
        sum(tasks.processing_time_business_seconds) as process_processing_time_business_seconds,
        sum(tasks.resolution_time_calendar_seconds) as process_resolution_time_calendar_seconds,
        sum(tasks.resolution_time_business_seconds) as process_resolution_time_business_seconds,
        processes.process_country as country_code
    from {{ ref('int_ops_workbench_process_steps') }} as processes
    left join int_workbench_tasks as tasks
        on processes.process_step_id = tasks.process_step_id
    group by all
),

stg_ops_process_changelog as (
    select *
     from {{ ref('stg_google_sheets_deel__ops_process_changelog') }}
     where tool = 'workbench'
),

tasks_from_google_sheet as (
    select
        t.task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        process.team as team,
        process.operational_unit as operational_unit,
        case
            {% for row in task_mapping %}
                {% if row[3] == 'equals' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                        and task_type_name = '{{ row[1] }}'
                {% elif row[3] == 'contains' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                        and task_type_name ilike '%{{ row[1] }}%'
                {% elif row[3] == 'list' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                        and task_type_name in {{ row[1] }}
                {% elif row[3] == 'any' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                {% endif %}
                    -- these are common filters required for all task types
--                     and (has_assignee_id or not {{ row[5] }}) -- if assignee id is required then has_assignee_id needs to be true, otherwise it can be true or false
                    and created_at between '{{ row[6] }}' and '{{ row[7] }}' -- was the task created after the process was activated and before it was deactivated
                    then '{{ row[0] }}'
            {% endfor %}
        end as task_type,
        t.task_type_name as task_subtype,
        t.status,
        t.created_at as started_at,
        t.completed_at,
        t.assignee_id,
        t.assignee_user_id,
        t.assignee_email,
        t.time_to_complete_calendar_seconds,
        t.resolution_time_calendar_seconds,
        t.processing_time_calendar_seconds,
        t.resolution_time_business_seconds,
        t.processing_time_business_seconds,
        null as resolution_time_sla_target_seconds, -- all GSC task SLAs are processing time, not resolution time
        t.sla_time_seconds_historic as processing_time_sla_target_seconds,
        null as is_resolution_time_sla_target_in_business_hours,
        t.is_sla_in_business_hours as is_processing_time_sla_target_in_business_hours,
        t.sla_target_at,
        t.is_breached_sla,
        t.country as country_code,
        (process.is_workbench_assignee_required and not t.has_assignee_id) as was_ai_involved,
        (process.is_workbench_assignee_required and not t.has_assignee_id) as was_fully_ai_handled

    from int_workbench_tasks as t
    left join stg_ops_process_changelog as process
        on task_type = process.process_join_key
        and t.created_at between process.effective_from and process.effective_to
    where task_type is not null
),

fincrime_tasks as (
    select
        task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        'FinCrime' as team,
        team as operational_unit,
        task_type_name_cleaned as task_type,
        null as task_subtype,
        status,
        created_at as started_at,
        completed_at,
        assignee_id,
        assignee_user_id,
        assignee_email,
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        sla_target_at,
        is_breached_sla,
        country as country_code,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from int_workbench_tasks
    where
        task_type_name in ('Entity CDD', 'Contractor Entity CDD', 'US PAYROLL RFI', 'AML Screening', 'Entity EDD', 'Fintech - US CONTRACTOR ENTITY RFI')
),

fincrime_transaction_monitoring as (
    select
        task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        'FinCrime' as team,
        team as operational_unit,
        'transaction_monitoring' as task_type,
        case
            when name like '%Payments%' then 'payments'
            when name like '%Withdrawals%' then 'withdrawals'
        end as task_subtype,
        status,
        created_at as started_at,
        completed_at,
        assignee_id,
        assignee_user_id,
        assignee_email,
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        sla_target_at,
        is_breached_sla,
        country as country_code,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from int_workbench_tasks
    where
        source_type in ('TRANSACTION_MONITORING')
        and task_subtype is not null
),

fintech_operations as (
    select
        task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        team_name_cleaned as team,
        team as operational_unit,
        task_type_name_cleaned as task_type,
        name as task_subtype,
        status,
        created_at as started_at,
        completed_at,
        assignee_id,
        assignee_user_id,
        assignee_email,
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        sla_target_at,
        is_breached_sla,
        country as country_code,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from int_workbench_tasks
    where
        team_name in ('FinTech Support ', 'PaymentOps')
        and task_type_name not ilike 'do not use%'
),

hrx_tasks as ( -- HRX uses processes instead of tasks to measure workload as requested by Fernando
    select
        process_id::string as task_id,
        'workbench_process_id' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        process_template_name as task_type,
        null as task_subtype,
        process_status as status,
        process_started_at as started_at,
        process_completed_at as completed_at,
        assignee_id,
        assignee_user_id,
        assignee_email,
        time_to_complete_calendar_seconds,
        process_resolution_time_calendar_seconds as resolution_time_calendar_seconds, -- we don't distinguish between
        process_processing_time_calendar_seconds as processing_time_calendar_seconds,
        process_resolution_time_business_seconds as resolution_time_business_seconds,
        process_processing_time_business_seconds as processing_time_business_seconds,
        null as resolution_time_sla_target_seconds,
        null as processing_time_sla_target_seconds,
        null as is_resolution_time_sla_target_in_business_hours,
        null as is_processing_time_sla_target_in_business_hours,
        process_estimated_due_at as sla_target_at,
        is_process_sla_breached as is_breached_sla,
        country_code,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from int_process_steps
    where
        team_name in ('HRX')
),

credit_control_tasks as (
    select
        task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        team_name_cleaned as team,
        team as operational_unit,
        task_type_name_cleaned as task_type,
        null as task_subtype,
        status,
        created_at as started_at,
        completed_at,
        assignee_id,
        assignee_user_id,
        assignee_email,
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        sla_target_at,
        is_breached_sla,
        country as country_code,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from int_workbench_tasks
    where
        team_name in ('Credit Control')
),

unioned_tasks as (
    select *
    from fincrime_tasks

    union all

    select *
    from fincrime_transaction_monitoring

    union all

    select *
    from fintech_operations

    union all

    select *
    from tasks_from_google_sheet

    union all

    select *
    from hrx_tasks

    union all

    select *
    from credit_control_tasks
),

final as (
    select
        -- IDs
        task_id,
        assignee_id::string as tool_assignee_id,
        assignee_user_id::string as deel_user_assignee_id,

        -- Strings
        'workbench' as tool,
        task_id_type,
        team,
        operational_unit,
        task_type,
        task_subtype,
        null as resolution_time_sla_name,
        iff(processing_time_sla_target_seconds is not null, 'Workbench Task Configuration SLA', null) as processing_time_sla_name,
        assignee_email,
        status as tool_status,
        country_code,

        -- Numerics
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,

        -- Timestamps
        started_at,
        completed_at,
        sla_target_at,

        -- Booleans
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        null as is_resolution_time_sla_breached, -- WB has TPT SLAs, not TRT
        is_breached_sla as is_processing_time_sla_breached,
        is_breached_sla as is_on_time_completion_sla_breached,
        was_ai_involved,
        was_fully_ai_handled,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from unioned_tasks
)

select *
from final
