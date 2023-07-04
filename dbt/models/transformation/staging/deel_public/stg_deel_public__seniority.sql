-- stg_deel_public__seniority.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as seniority_id,
        level as seniority_level,
        name as seniority_name,
        enabled as is_enabled,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_public', 'seniority') }}
    where _fivetran_deleted = false
)

select *
from final
