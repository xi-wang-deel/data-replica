-- int_ops_workload_workbench_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

{% set get_wb_task_mapping %}
     select
        cleaned_process_name,
        task_type_name,
        workbench_team_name,
        task_type_comparison,
        operational_unit,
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
        iff(team_name = 'PaymentOps', 'Payment Operations', trim(team_name)) as team_name_cleaned,
        lower(replace(task_type_name, ' ', '_')) as task_type_name_cleaned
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
                    when team_name = '{{ row[2] }}' and task_type_name = '{{ row[1] }}'
                        then '{{ row[4] }}'
                {% elif row[3] == 'contains' %}
                    when team_name = '{{ row[2] }}' and task_type_name ilike '%{{ row[1] | replace("'", "") }}%'
                        then '{{ row[4] }}'
                {% elif row[3] == 'list' %}
                    when team_name = '{{ row[2] }}' and task_type_name in {{ row[1] }}
                        then '{{ row[4] }}'
                {% endif %}
            {% endfor %}
        end as operational_unit,
        case
            {% for row in task_mapping %}
                {% if row[3] == 'equals' %}
                    when team_name = '{{ row[2] }}' and task_type_name = '{{ row[1] }}'
                        then '{{ row[0] }}'
                {% elif row[3] == 'contains' %}
                    when team_name = '{{ row[2] }}' and task_type_name ilike '%{{ row[1] | replace("'", "") }}%'
                        then '{{ row[0] }}'
                {% elif row[3] == 'list' %}
                    when team_name = '{{ row[2] }}' and task_type_name in {{ row[1] }}
                        then '{{ row[0] }}'
                {% endif %}
            {% endfor %}
        end as task_type,
        --         task_type_name_cleaned as task_type,
        task_type_name as task_subtype,
        created_at as started_at,
        completed_at,
        datediff(hour, created_at, completed_at) as duration_hours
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
        created_at as started_at,
        completed_at,
        datediff(hour, created_at, completed_at) as duration_hours
    from int_workbench_tasks
    where
        task_type_name in ('Entity CDD', 'Contractor Entity CDD', 'US PAYROLL RFI')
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
        created_at as started_at,
        completed_at,
        datediff(hour, created_at, completed_at) as duration_hours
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
        created_at as started_at,
        completed_at,
        datediff(hour, created_at, completed_at) as duration_hours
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

        -- Strings
        'workbench' as tool,
        task_id_type,
        team,
        operational_unit,
        task_type,
        task_subtype,

        -- Numerics
        duration_hours,

        -- Timestamps
        started_at,
        completed_at,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from unioned_tasks
)

select *
from final
