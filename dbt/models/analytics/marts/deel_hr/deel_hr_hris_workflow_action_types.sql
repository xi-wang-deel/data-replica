-- hris_workflow_action_types.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_public',
    tags = ['deel_public', 'hourly']
    )
}}

with final as (
    select *
    from
        {{ ref('stg_deel_public__hris_workflow_action_types') }}
)

select * from final
