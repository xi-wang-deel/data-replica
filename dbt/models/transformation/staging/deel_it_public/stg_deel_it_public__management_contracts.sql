-- stg_deel_it_public__management_contracts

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
        status,
        contract_id,
        organization_id,
        variant_id,
        pending_on,
        cast(created_at as timestamp) as created_at,
        cast(created_at as date) as created_date,
        created_by,
        cast(updated_at as timestamp) as updated_at,
        updated_by,
        active_on as active_at,
        cancelled_on as cancelled_at,
        ended_on as ended_at,
        type as management_contract_type,
        billing_to_address_id,
        billing_entity_id,
        hofy_subsidiary_id
    from {{ source('deelit_public_stream', 'management_contracts') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
