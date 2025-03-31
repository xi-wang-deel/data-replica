-- fact_department_change_logs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
) }}

with recursive department_hierarchy as (
    -- Base case: Select all records from the first attributed department
    select
        hris_profile_id,
        worker_id,
        null as from_department,
        department as to_department,
        dbt_valid_from as change_date,
        department_order
    from {{ ref('int_department_changes') }}
    where department_order = 1
    union all

    -- Recursive case: Join with the next department_order + 1
    select
        d.hris_profile_id,
        d.worker_id,
        h.to_department as from_department,
        d.department as to_department,
        d.dbt_valid_from as change_date,
        d.department_order
    from {{ ref('int_department_changes') }} as d
        inner join department_hierarchy as h
            on
                d.hris_profile_id = h.hris_profile_id
                and d.department_order = h.department_order + 1
)

select
    {{ dbt_utils.generate_surrogate_key(['hris_profile_id', 'department_order' ]) }} as unique_key,
    hris_profile_id,
    worker_id,
    from_department,
    to_department,
    change_date,
    department_order
from department_hierarchy
where from_department is not null or to_department is not null -- as the logs come from a snapshot, sometimes the first created record registers a null, so we are excluding it
