-- deel_abandoned_contracts.sql
{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
    enabled = false
  )
}}


with final as (
    select

        -- IDs
        contract_id,

        -- Strings

        -- Numerics

        -- Booleans
        did_client_opt_out,
        is_postgres_deleted,

        -- Timestamps
        terminated_at,
        email_sent_at,
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ ref('stg_deel_public__abandoned_contracts') }}

)

select *
from final
