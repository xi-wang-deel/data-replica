-- stg_deel_amendments__signature_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_amendments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as signature_request_id,

        -- Strings
        status,

        -- Numerics
        "ORDER" as signature_order,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_amendments', 'signature_requests') }}
    where _fivetran_deleted = false
)

select *
from final
