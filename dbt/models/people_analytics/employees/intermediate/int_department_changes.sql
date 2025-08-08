-- int_department_changes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_employees',
    tags = ['people'],
    )
}}

with department_base as (
    select
        hris_profile_id,
        'Org Department' as changed_field,
        department,
        dbt_valid_from,
        dbt_valid_to

    from {{ ref('departments_snapshot') }}
    qualify row_number() over (partition by hris_profile_id, department order by dbt_valid_from) = 1 -- retrieves only the changes of the department, as the snapshot will record any changes in the department route
    order by dbt_valid_from desc
),

departments_order as (
    select
        *,
        row_number() over (partition by hris_profile_id order by dbt_valid_from) as department_order
    from department_base
),

finance_department_base as (
    select
        hris_profile_id,
        'Finance Department' as changed_field,
        finance_department as department,
        dbt_valid_from,
        dbt_valid_to

    from {{ ref('departments_snapshot') }}
    qualify row_number() over (partition by hris_profile_id, finance_department order by dbt_valid_from) = 1 -- retrieves only the changes of the finance department, as the snapshot will record any changes in the department route
    order by dbt_valid_from desc
),

finance_departments_order as (
    select
        *,
        row_number() over (partition by hris_profile_id order by dbt_valid_from) as finance_department_order
    from finance_department_base
),

department_top_level_base as (
    select
        hris_profile_id,
        'Department Top Level' as changed_field,
        trim(split_part(department_top_level, '-', 1)) as department, -- workaround for faulty entries, like R&D - Engineering or S&M - Sales
        dbt_valid_from,
        dbt_valid_to

    from {{ ref('departments_snapshot') }}
    qualify row_number() over (partition by hris_profile_id, department_top_level order by dbt_valid_from) = 1 -- retrieves only the changes of the department top level, as the snapshot will record any changes in the department route
    order by dbt_valid_from desc
),

department_top_level_order as (
    select
        *,
        row_number() over (partition by hris_profile_id order by dbt_valid_from) as department_top_level_order
    from department_top_level_base
),

unioned_changes as (
    select
        hris_profile_id,
        changed_field,
        department,
        dbt_valid_from,
        dbt_valid_to,
        department_order as change_order
    from departments_order

    union all

    select
        hris_profile_id,
        changed_field,
        department,
        dbt_valid_from,
        dbt_valid_to,
        finance_department_order as change_order
    from finance_departments_order

    union all

    select
        hris_profile_id,
        changed_field,
        department,
        dbt_valid_from,
        dbt_valid_to,
        department_top_level_order as change_order
    from department_top_level_order
    
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['u.hris_profile_id', 'u.dbt_valid_from', 'u.changed_field' ])}} as unique_key,
        c.worker_id,
        u.hris_profile_id,
        u.changed_field,
        u.department,
        u.dbt_valid_from,
        case when max(u.change_order) over (partition by c.worker_id) = u.change_order then null else u.dbt_valid_to end as dbt_valid_to, -- the latest department order should have dbt_valid_to set as null. This is necessary because the snapshot will record any changes in the department route, thus adding a dbt_valid_to even if the department hasn't changed
        u.change_order 

    from unioned_changes as u
    left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
        on c.hris_profile_id =  u.hris_profile_id
    where c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    and c.is_primary_employment
)

select * from final
