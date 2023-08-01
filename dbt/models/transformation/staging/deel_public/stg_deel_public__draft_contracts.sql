-- stg_deel_public__draft_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as draft_contract_id,
        contract_id,
        organization_id,
        --todo: fix integration type, prod changed to lowercase
        case
            when origin['code'] = 'BAMBOOHRGP' then 'Bamboo'
            when origin['code'] = 'GREENHOUSE' then 'GreenHouse'
            when origin['code'] = 'ASHBYHQ' then 'Ashby'
            when origin['code'] = 'HIBOB' then 'Hibob'
        end as integration_type,
        data['name']::text as draft_name,
        data['type']::text as contract_type,
        data,
        created_at,
        updated_at,
        deleted_at,

        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'draft_contracts') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
