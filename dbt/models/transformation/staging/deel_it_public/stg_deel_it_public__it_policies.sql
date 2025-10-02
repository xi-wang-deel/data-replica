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
        hardware_policy_id,
        _record_merged_at as snowflake_record_merged_at
    from {{ source('deelit_public_stream', 'it_policies') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
