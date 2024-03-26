-- dim_gp_entities.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

-- this is a view since it's just a select * from underlying table

with final as (
    select *
    from {{ ref('dim_gp_entities_historical') }}
    qualify row_number() over (partition by payroll_legal_entity_id order by entity_setting_created_at desc) = 1
)

select *
from final
