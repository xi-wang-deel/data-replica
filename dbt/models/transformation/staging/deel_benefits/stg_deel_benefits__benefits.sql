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
        created_at,
        updated_at
    from {{ source('deel_benefits', 'benefits') }}
    where _fivetran_deleted = false
)

select *
from final
