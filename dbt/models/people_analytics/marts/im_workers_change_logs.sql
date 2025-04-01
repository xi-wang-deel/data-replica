-- im_workers_change_logs
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

-- Get all managers changes
with manager_changes as (
    select
        worker_id,
        'Manager' as changed_field,
        from_manager as old_value,
        to_manager as new_value,
        change_date, 
        manager_order - 1 as change_order -- considering that the first value isn't a change, but rather the first attribution
    from
        {{ ref('fact_manager_change_logs') }}
    where
        manager_order > 1 -- excluding the frist attribution, as it is not a change per se
),

-- Get all departments changes
department_changes as (
    select
        worker_id,
        'Department' as changed_field,
        from_department as old_value,
        to_department as new_value,
        change_date, 
        department_order - 1 as change_order -- considering that the first value isn't a change, but rather the first attribution
    from
        {{ ref('fact_department_change_logs') }}
    where
        department_order > 1 -- excluding the frist attribution, as it is not a change per se
),

unioned_changes as (
    select 
        worker_id,
        changed_field,
        old_value,
        new_value,
        change_date, 
        change_order
    from manager_changes

    union all

    select 
        worker_id,
        changed_field,
        old_value,
        new_value,
        change_date, 
        change_order
    from department_changes
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['worker_id', 'changed_field', 'change_date'] )}} as unique_key,
        *
    from unioned_changes
)

select * from final
