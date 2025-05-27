-- fact_calcom_routing_form_submissions

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}


with final as (
    select * from {{ ref('int_calcom_routing_form_submissions') }}
)

select * from final
