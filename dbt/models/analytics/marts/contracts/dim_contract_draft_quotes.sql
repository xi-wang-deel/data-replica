--  dim_contract_draft_quotes.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- Primary Key
        draft_quote_id,

        -- IDs
        public_id,
        contract_id,
        organization_id,
        created_by_profile_id,

        -- Strings
        contract_type,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_public__draft_quotes') }}
)

select *
from final
