-- stg_deel_integrations__integration_categories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['integration_category', 'integration_name']) }} as unique_key,
        integration_category,
        integration_name
    from {{ ref('integration_categories') }}

)

select *
from final
