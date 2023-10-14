-- stg_deel_public__equipment_to_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select

    -- IDs
    id as equipment_to_contract_id,
    equipmentid as equipment_id,
    equipmentcontractid as equipment_contract_id

from {{ source('deel_public', 'equipmenttocontracts') }}
where not _fivetran_deleted and deleted_at is null


