-- stg_deel_public__contract_copies.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --  IDs
        id as contract_copy_id,
        public_id,
        initiated_by_profile_id,
        source_contract_id,
        target_contract_id,
        organization_id,

        -- Strings
        type,
        source_contract_status,
        source_contract_shielded_status,
        target_contract_shielded_status,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'contract_copies') }}
    where
        "_meta/op" != 'd'
)

select *
from final
