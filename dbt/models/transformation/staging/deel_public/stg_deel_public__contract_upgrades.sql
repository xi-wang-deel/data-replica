-- stg_deel_public__contract_upgrades.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
     select
       -- IDs
       id as contract_upgrade_id,
       original_contract_id,
       upgraded_contract_id,
       -- Timestamps
       updated_at::timestamp_tz as updated_at,
       created_at::timestamp_tz as created_at

    from {{ source('deel_public_stream', 'contract_upgrades') }}
    where "_meta/op" != 'd'
)

select *
from final
