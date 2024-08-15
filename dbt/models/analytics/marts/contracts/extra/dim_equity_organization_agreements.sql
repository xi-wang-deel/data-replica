-- dim_equity_organization_agreements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        equity_organization_agreement_id,
        public_id,
        organization_id,
        file_id,

        -- Strings
        type,
        status,
        created_as_type,
        exhibit_letter,
        section_number,

        -- Numbers
        price_per_eor,

        -- Timestamps
        created_at,
        updated_at,
        signed_at,
        date_of_msa

    from {{ ref('stg_deel_public__equity_organization_agreements') }}
)

select *
from final
