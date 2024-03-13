-- stg_api__gainsight_task_api_data.sql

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
        gsid as task_id,
        true as is_task_deleted
    from {{ source('api', 'gainsight_task_api_data') }}
)

select *
from final
