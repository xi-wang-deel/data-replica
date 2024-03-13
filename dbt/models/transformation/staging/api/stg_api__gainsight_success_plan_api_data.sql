-- stg_api__gainsight_success_plan_api_data.sql

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as success_plan_id,
        true as is_success_plan_deleted
    from {{ source('api', 'gainsight_successplan_api_data') }}
)

select *
from final
