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
    {{ dbt_utils.generate_surrogate_key(['hris_profile_id', 'manager_order' ])}} as unique_key,
    hris_profile_id,
    worker_id,
    from_manager,
    to_manager,
    change_date,
    manager_order
from manager_hierarchy
where from_manager is not null or to_manager is not null -- as the logs come from a snapshot, sometimes the first created record registers a null, so we are excluding it
