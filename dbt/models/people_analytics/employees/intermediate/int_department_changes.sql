-- int_department_changes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_employees',
    tags = ['people'],
    )
}}

with base as (
    select
        hris_profile_id,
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
    from base
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.hris_profile_id', 'd.dbt_valid_from' ])}} as unique_key,
        c.worker_id,
        d.hris_profile_id,
        d.department,
        d.dbt_valid_from,
        case when max(d.department_order) over (partition by c.worker_id) = d.department_order then null else d.dbt_valid_to end as dbt_valid_to, -- the latest department order should have dbt_valid_to set as null. This is necessary because the snapshot will record any changes in the department route, thus adding a dbt_valid_to even if the department hasn't changed
        d.department_order 

    from departments_order as d
    left join {{ ref('ddd_int_worker_contracts') }} as c
        on c.hris_profile_id =  d.hris_profile_id
    where c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    and c.is_primary_employment
)

select * from final
