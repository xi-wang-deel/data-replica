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
        "_meta/op" = 'd' as is_postgres_deleted,

        -- Timestamps
        terminated_at::timestamp_tz as terminated_at,
        email_sent_at::timestamp_tz as email_sent_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'abandoned_contracts') }}
)

select *
from final
