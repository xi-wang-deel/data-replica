-- stg_deel_public__hris_profile_demographic_options

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as hris_profile_demographic_option_id,
        name,
        demographic_option_type,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_public', 'hris_profile_demographic_options') }}
    where _fivetran_deleted = false
)

select *
from final
