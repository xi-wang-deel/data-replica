-- int_manager_changes.sql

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
        m.hris_profile_id,
        m.manager_preferred_name,
        m.dbt_valid_from,
        m.dbt_valid_to

    from {{ ref('managers_snapshot') }} as m
        left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
            on c.hris_profile_id = m.hris_profile_id
    where c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    qualify row_number() over (partition by m.hris_profile_id, m.manager_preferred_name order by m.dbt_valid_from) = 1 -- retrieves only the (first) changes of the direct manager, as the snapshot will record any changes in the manager route

),

managers_order as (
    select
        *,
        row_number() over (partition by hris_profile_id order by dbt_valid_from) as manager_order
    from base
    qualify not (manager_preferred_name is null and dbt_valid_to is not null and manager_order = 1) -- there are multiple workers that had their manager set on a mass upload, but their first entry before this was null, this qualify removes it
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['m.hris_profile_id', 'm.dbt_valid_from' ]) }} as unique_key,
        c.worker_id,
        m.hris_profile_id,
        m.manager_preferred_name,
        m.dbt_valid_from,
        case when max(m.manager_order) over (partition by c.worker_id) = m.manager_order then null else m.dbt_valid_to end as dbt_valid_to, -- the latest manager order should have dbt_valid_to set as null. This is necessary because the snapshot will record any changes in the manager route, thus adding a dbt_valid_to even if the direct manager hasn't changed
        case when min(m.manager_order) over (partition by c.worker_id) = 2 then m.manager_order - 1 else m.manager_order end as manager_order -- if the min manager order is 2, it means that the manager order 1 was deleted, therefore all the remaining manager orders needs to be shifted down by 1

    from managers_order as m
        left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
            on c.hris_profile_id = m.hris_profile_id
    where c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
       and c.is_primary_employment
)

select * from final
