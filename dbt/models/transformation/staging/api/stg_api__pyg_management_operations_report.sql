-- stg_api__pyg_management_operations_report.sql

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['portal', 'file_date', 'region_code']) }} as unique_key,
        portal,
        upper(region_code) as country_code,
        num_entities as cnt_entities,
        employees as cnt_employees,
        file_date,
        employees_total as cnt_employees_total
    from {{ source('api', 'pyg_management_operations_report') }}
)

select *
from final
