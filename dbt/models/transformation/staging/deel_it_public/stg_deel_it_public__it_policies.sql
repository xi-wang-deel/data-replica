-- stg_deel_it_public__it_policies

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        name,
        note,
        color,
        is_default,
        organization_id,
        hardware_policy_id
    from {{ source('deelit_public_stream', 'it_policies') }}

)

select *
from final
