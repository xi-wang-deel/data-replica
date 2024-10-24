-- stg_deel_public__hris_profile_nationalities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as hris_profile_nationality_id,
        hris_profile_id,
        code,
        created_at,
        _fivetran_synced
    from {{ source('deel_public', 'hris_profile_nationalities') }}
    where _fivetran_deleted = false
)

select *
from final
