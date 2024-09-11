{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select *
    from
        {{ source('datalake_sharing', 'snapshots_canvas_step_shared') }}
    qualify row_number() over (partition by api_id order by time desc) = 1 -- filter out non-current canvas steps names
)

select *
from final
