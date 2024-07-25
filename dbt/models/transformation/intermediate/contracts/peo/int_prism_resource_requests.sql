-- int_prism_resource_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'deel_contract_id',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with

contracts_per_event as (

    select
        resource_id,
        array_agg(distinct deel_contract_id) as contract_id
    from {{ ref('stg_deel_peo__peo_user_events') }}
    group by 1

),

final as (
    select
        -- IDs
        prr.prism_resource_request_id,
        prr.public_id,
        prr.external_entity_id,
        c.contract_id,

        -- Strings
        prr.description,
        prr.status,
        prr.resource,

        -- Timestamps
        prr.created_at,
        prr.updated_at

    from {{ ref('stg_deel_peo__prism_resource_requests') }} as prr
        left join contracts_per_event as c
            on prr.public_id = c.resource_id
)

select *
from final
