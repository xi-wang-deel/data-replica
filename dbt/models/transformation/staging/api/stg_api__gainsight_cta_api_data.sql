-- stg_api__gainsight_cta_api_data.sql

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
        gsid as cta_id,
        true as is_cta_deleted
    from {{ source('api', 'gainsight_cta_api_data') }}
)

select *
from final
