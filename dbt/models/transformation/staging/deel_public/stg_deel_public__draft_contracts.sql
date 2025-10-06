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
        --IDs
        id as draft_contract_id,
        contract_id,
        organization_id,
        --Timestamps
        created_at,
        updated_at,
        deleted_at,
        --Semi-structured data
        case
            when lower(origin['code']) = 'bamboohrgp' then 'Bamboo'
            when lower(origin['code']) = 'greenhouse' then 'GreenHouse'
            when lower(origin['code']) = 'ashbyhq' then 'Ashby'
            when lower(origin['code']) = 'hibob' then 'Hibob'
            when lower(origin['code']) = 'workday' then 'Workday'
            when lower(origin['code']) = 'workable' then 'Workable'
            when lower(origin['code']) = 'lever' then 'Lever'
        end as integration_type,
        data['name']::text as draft_name,
        data['type']::text as contract_type,
        data::text as data
    from {{ source('deel_public', 'draft_contracts') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
