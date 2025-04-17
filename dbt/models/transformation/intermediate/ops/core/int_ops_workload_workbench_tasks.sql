-- int_ops_workload_workbench_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_workbench_tasks as (
    select
        *,
        iff(team_name = 'PaymentOps', 'Payment Operations', trim(team_name)) as team_name_cleaned,
        lower(replace(task_type_name, ' ', '_')) as task_type_name_cleaned
    from {{ ref('int_ops_workbench_tasks') }}
),

fincrime_tasks as (
    select
        task_id::string as task_id,
        'workbench_task_id' as task_id_type,
        'FinCrime' as team,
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
),

final as (
    select
        -- IDs
        task_id,

        -- Strings
        'workbench' as tool,
        task_id_type,
        team,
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
