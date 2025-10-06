-- stg_deel_benefits__benefits.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as benefit_id,
        name,
        description,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from {{ source('deel_benefits_stream', 'benefits') }}
    where "_meta/op" != 'd'
)

select *
from final
