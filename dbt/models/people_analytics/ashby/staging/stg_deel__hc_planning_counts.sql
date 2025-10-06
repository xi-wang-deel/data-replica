-- stg_deel__hc_planning_counts

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'recruiting',
    tags = ['people', 'ashby'],
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hc_planning_group', 'month']) }} as unique_key,
        hc_planning_group,
        month::date as planning_month,
        planned_role_count
    from {{ ref('ashby_hc_2025_plan') }}
)

select * from final
