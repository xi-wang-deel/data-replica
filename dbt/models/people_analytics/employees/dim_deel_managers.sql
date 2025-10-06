-- dim_deel_managers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with recursive managers_multilayers as (
    -- Base case: Start with all workers and their direct managers
    select
        ws.worker_id,
        ws.preferred_full_name as preferred_name,
        ws.manager_worker_id,
        concat(ws.manager_preferred_name, ' * ', ws.manager_worker_id, ' * ', ws.manager_work_email) as manager_route
    from
        {{ source('ddd_people', 'dim_workers_source') }} as ws
    where
        ws.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'

    union all

    -- Recursive case: Join with the next level manager
    select
        mh.worker_id,
        mh.preferred_name,
        ws.manager_worker_id,
        concat(mh.manager_route, ' / ', ws.manager_preferred_name, ' * ', ws.manager_worker_id, ' * ', ws.manager_work_email) as manager_route
    from managers_multilayers as mh
        inner join {{ source('ddd_people', 'dim_workers_source') }} as ws on mh.manager_worker_id = ws.worker_id
    where
        mh.manager_worker_id is not null
        and ws.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

manager_base as (
    select * from managers_multilayers
    where manager_worker_id = 1
), -- get only the top most record, because we only need a complete manager route

expanded_table as (
    select
        m.worker_id,
        m.preferred_name,
        trim(split_part(s.value, '*', 1)) as manager_name,
        split_part(s.value, '*', 2)::int as manager_worker_id,
        split_part(s.value, '*', 3) as manager_work_email,
        s.index as manager_level
    from manager_base as m,
        lateral split_to_table(m.manager_route, '/') as s

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['worker_id','manager_worker_id']) }} as unique_key,
        *

    from expanded_table
)

select * from final
