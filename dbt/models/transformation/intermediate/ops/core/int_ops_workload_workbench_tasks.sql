-- int_ops_workload_workbench_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

{% set get_wb_task_mapping %}
     select
        cleaned_process_name,
        trim(task_type_name) as task_type_name,
        trim(workbench_team_name) as workbench_team_name,
        task_type_comparison,
        operational_unit,
        is_assignee_required,
        activated_at,
        deactivated_at
     from {{ ref('stg_google_sheets_deel__gsheet_ops_workbench_tasks') }}
{% endset %}

{% set task_mapping_logic = run_query(get_wb_task_mapping) %}
{% if execute %}
    {% set task_mapping = task_mapping_logic.rows.values() %}
{% else %}
    {% set task_mapping = [] %}
{% endif %}

with int_workbench_tasks as (
    select
        *,
        (assignee_id is not null) as has_assignee_id,
        iff(team_name = 'PaymentOps', 'Payment Operations', trim(team_name)) as team_name_cleaned,
        lower(replace(task_type_name, ' ', '_')) as task_type_name_cleaned,
        iff(is_task_completed, coalesce(sla_paused_at, completed_at), null) as resolution_time_end_at,
        coalesce(sla_started_at, least(moved_to_do_at, moved_in_progress_at), created_at) as resolution_time_start_at,
        datediff(second, created_at, resolution_time_end_at) as time_to_complete_calendar_seconds,
        datediff(second, resolution_time_start_at, resolution_time_end_at) as resolution_time_calendar_seconds,
        resolution_time_calendar_seconds - coalesce(time_paused_seconds, 0) as processing_time_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('resolution_time_start_at', 'resolution_time_end_at') }} as resolution_time_business_seconds,
        resolution_time_business_seconds - coalesce(time_paused_business_seconds, 0) as processing_time_business_seconds,
        iff(is_sla_paused_by_status_change, null, sla_time_seconds_historic) as resolution_time_sla_target_seconds,
        iff(is_sla_paused_by_status_change, sla_time_seconds_historic, null) as processing_time_sla_target_seconds,
        iff(resolution_time_sla_target_seconds is not null, is_sla_in_business_hours, null) as is_resolution_time_sla_target_in_business_hours,
        iff(processing_time_sla_target_seconds is not null, is_sla_in_business_hours, null) as is_processing_time_sla_target_in_business_hours
    from {{ ref('int_ops_workbench_tasks') }}
),

tasks_from_google_sheet as (
    select
        task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        'Global Service Center' as team,
        case
            {% for row in task_mapping %}
                {% if row[3] == 'equals' %}
                    when team_name_cleaned = '{{ row[2] }}' and task_type_name = '{{ row[1] }}'
                        then '{{ row[4] }}'
                {% elif row[3] == 'contains' %}
                    when team_name_cleaned = '{{ row[2] }}' and task_type_name ilike '%{{ row[1] | replace("'", "") }}%'
                        then '{{ row[4] }}'
                {% elif row[3] == 'list' %}
                    when team_name_cleaned = '{{ row[2] }}' and task_type_name in {{ row[1] }}
                        then '{{ row[4] }}'
                {% elif row[3] == 'any' %}
                    when team_name_cleaned = '{{ row[2] }}'
                        then '{{ row[4] }}'
                {% endif %}
            {% endfor %}
        end as operational_unit,
        case
            {% for row in task_mapping %}
                {% if row[3] == 'equals' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                        and task_type_name = '{{ row[1] }}'
                {% elif row[3] == 'contains' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                        and task_type_name ilike '%{{ row[1] | replace("'", "") }}%'
                {% elif row[3] == 'list' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                        and task_type_name in {{ row[1] }}
                {% elif row[3] == 'any' %}
                    when
                        team_name_cleaned = '{{ row[2] }}'
                {% endif %}
                    -- these are common filters required for all task types
                    and (has_assignee_id or not {{ row[5] }}) -- if assignee id is required then has_assignee_id needs to be true, otherwise it can be true or false
                    and created_at between '{{ row[6] }}' and '{{ row[7] }}' -- was the task created after the process was activated and before it was deactivated
                    then '{{ row[0] }}'
            {% endfor %}
        end as task_type,
        task_type_name as task_subtype,
        status,
        created_at as started_at,
        resolution_time_end_at as completed_at,
        assignee_id,
        assignee_user_id,
        assignee_email,
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        null as resolution_time_sla_target_seconds, -- all GSC task SLAs are processing time, not resolution time
        sla_time_seconds_historic as processing_time_sla_target_seconds,
        null as is_resolution_time_sla_target_in_business_hours,
        is_sla_in_business_hours as is_processing_time_sla_target_in_business_hours,
        is_breached_sla

    from int_workbench_tasks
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
        resolution_time_end_at as completed_at,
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
        is_breached_sla
    from int_workbench_tasks
    where
        task_type_name in ('Entity CDD', 'Contractor Entity CDD', 'US PAYROLL RFI', 'AML Screening')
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
        resolution_time_end_at as completed_at,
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
        is_breached_sla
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
        resolution_time_end_at as completed_at,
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
        is_breached_sla
    from int_workbench_tasks
    where
        team_name in ('FinTech Support ', 'PaymentOps')
        and task_type_name not ilike 'do not use%'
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
        'Workbench Task Configuration SLA' as processing_time_sla_name,
        assignee_email,
        status as tool_status,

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

        -- Booleans
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        iff(
            resolution_time_sla_target_seconds is not null, -- check if the SLA applied is TPT or TRT
            is_breached_sla,
            null
        ) as is_resolution_time_sla_breached,
        iff(
            processing_time_sla_target_seconds is not null,
            is_breached_sla,
            null
        ) as is_processing_time_sla_breached,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from unioned_tasks
)

select *
from final
