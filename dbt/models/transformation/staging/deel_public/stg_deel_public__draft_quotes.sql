-- stg_deel_public__draft_quotes

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- Primary Key
        id as draft_quote_id,

        -- IDs
        public_id,
        contract_id,
        organization_id,
        created_by_profile_id,

        -- Strings
        contract_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-Structured Data
        -- data -- Not useful for now, but keeping the field on standby


    from {{ source('deel_public_stream', 'draft_quotes') }}
    where
        "_meta/op" != 'd'
)

select *
from final
