-- dim_employee_contract_additional_info.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select *
    from {{ ref('int_employee_contract_additional_info') }}

)

select *
from final
