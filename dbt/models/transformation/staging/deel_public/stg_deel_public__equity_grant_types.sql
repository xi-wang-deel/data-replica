-- stg_deel_public__equity_grant_types.sql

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
        id as equity_grant_type_id,
        public_id,
        organization_id,

        -- Strings
        name as name,

        -- Numerics
        "ORDER" as order_number,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'equity_grant_types') }}
    where
        _fivetran_deleted = false
)

select *
from final
