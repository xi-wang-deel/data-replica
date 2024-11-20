-- int_deel_hr__hris_organization_demographic_configs.sql

{{ config(
    materialized = 'table',
    unique_key = 'hris_organization_demographic_config_id',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (

    select *

    from {{ ref('stg_deel_hr__hris_organization_demographic_configs') }}

)

select *
from final
