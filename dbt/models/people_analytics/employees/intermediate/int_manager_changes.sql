-- int_manager_changes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with base as (
    select
        hris_profile_id,
        manager_preferred_name,
        dbt_valid_from,
        dbt_valid_to

    from {{ ref('managers_snapshot') }}
    qualify row_number() over (partition by hris_profile_id, manager_preferred_name order by dbt_valid_from) = 1
    order by dbt_valid_from desc
),

managers_order as (
    select
        *,
        row_number() over (partition by hris_profile_id order by dbt_valid_from) as manager_order
    from base
)

select
    {{ dbt_utils.generate_surrogate_key(['m.hris_profile_id', 'm.dbt_valid_from' ])}} as unique_key,
    c.worker_id,
    m.*
from managers_order as m
left join {{ ref('ddd_int_worker_contracts') }} as c
    on c.hris_profile_id =  m.hris_profile_id
where c.organization_uuid = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
and c.is_primary_employment
