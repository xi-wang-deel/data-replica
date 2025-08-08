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
        changed_field,
        null as from_department,
        department as to_department,
        dbt_valid_from as change_date,
        change_order
    from {{ ref('int_department_changes') }}
    where change_order = 1
    union all

    -- Recursive case: Join with the next department_order + 1
    select
        d.hris_profile_id,
        d.worker_id,
        d.changed_field,
        h.to_department as from_department,
        d.department as to_department,
        d.dbt_valid_from as change_date,
        d.change_order
    from {{ ref('int_department_changes') }} as d
        inner join department_hierarchy as h
            on
                d.hris_profile_id = h.hris_profile_id
                and d.change_order = h.change_order + 1
                and d.changed_field = h.changed_field
)

select
    {{ dbt_utils.generate_surrogate_key(['c.deel_people_id', 'd.change_order', 'd.changed_field' ]) }} as unique_key,
    d.hris_profile_id,
    c.deel_people_id,
    d.worker_id,
    d.changed_field,
    d.from_department,
    d.to_department,
    d.change_date,
    d.change_order
from department_hierarchy as d
    left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
        on d.hris_profile_id = c.hris_profile_id
where
    c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    and c.is_primary_employment
