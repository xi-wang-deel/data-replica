-- stg_deel_public__provider_plans.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as provider_plan_id,
        benefit_provider_id,

        is_enabled,
        price,
        name,

        created_at,
        updated_at
    from
        {{ source('deel_public', 'provider_plans') }}
    where _fivetran_deleted = false
)

select *
from final

