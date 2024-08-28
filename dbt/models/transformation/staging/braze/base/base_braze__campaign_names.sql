{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with campaign_cte as (
    select *
    from
        {{ source('datalake_sharing', 'changelogs_campaign_shared') }}
    qualify row_number() over (partition by id order by time desc) = 1 -- filter out non-current campaign names
),

canvas_cte as (
    select *
    from
        {{ source('datalake_sharing', 'changelogs_canvas_shared') }}
    qualify row_number() over (partition by id order by time desc) = 1 -- filter out non-current campaign names
),

final as (
    select *
    from
        campaign_cte
    union
    select *
    from
        canvas_cte
)

select *
from final
