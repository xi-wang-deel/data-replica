-- fact_manager_change_logs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
) }}

with recursive manager_hierarchy as (
    -- Base case: Select all records from the first attributed manager
    select
        hris_profile_id,
        worker_id,
        null as from_manager,
        manager_preferred_name as to_manager,
        dbt_valid_from as change_date,
        manager_order
    from {{ ref('int_manager_changes') }}
    where manager_order = 1
    union all

    -- Recursive case: Join with the next manager_order + 1
    select
        m.hris_profile_id,
        m.worker_id,
        h.to_manager as from_manager,
        m.manager_preferred_name as to_manager,
        m.dbt_valid_from as change_date,
        m.manager_order
    from {{ ref('int_manager_changes') }} as m
        inner join manager_hierarchy as h
            on
                m.hris_profile_id = h.hris_profile_id
                and m.manager_order = h.manager_order + 1
)

select
    {{ dbt_utils.generate_surrogate_key(['c.deel_people_id', 'm.manager_order' ])}} as unique_key,
    m.hris_profile_id,
    c.deel_people_id,
    m.worker_id,
    m.from_manager,
    m.to_manager,
    m.change_date,
    m.manager_order
from manager_hierarchy as m
left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
    on m.hris_profile_id = c.hris_profile_id
where c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
and c.is_primary_employment
