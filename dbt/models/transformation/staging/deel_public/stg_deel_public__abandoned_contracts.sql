-- stg_deel_public__abandoned_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'contract_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        contract_id,

        -- Strings

        -- Numerics

        -- Booleans
        opt_out as did_client_opt_out,
        _fivetran_deleted as is_postgres_deleted,

        -- Timestamps
        terminated_at,
        email_sent_at,
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'abandoned_contracts') }}
)

select *
from final
