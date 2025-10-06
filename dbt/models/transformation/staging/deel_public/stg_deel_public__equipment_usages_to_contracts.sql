-- stg_deel_public__equipment_usages_to_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select

    -- IDs
    id as equipment_usage_to_contract_id,
    equipment_usage_id,
    equipment_contract_id,
    deleted_at

from {{ source('deel_public', 'equipment_usages_to_contracts') }}
where not _fivetran_deleted and deleted_at is null
