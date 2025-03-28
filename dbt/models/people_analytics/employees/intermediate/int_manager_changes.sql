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
    {{ dbt_utils.generate_surrogate_key(['hris_profile_id', 'dbt_valid_from' ])}} as unique_key,
    *
from managers_order
