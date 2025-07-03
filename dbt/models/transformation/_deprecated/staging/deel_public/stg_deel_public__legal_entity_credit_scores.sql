-- stg_deel_public__legal_entity_credit_scores.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_score_id',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_score_id,
        legal_entity_id,
        buyer_id as insurance_buyer_id,

        -- Strings
        credit_score,
        credit_limit_currency,

        -- Numerics
        credit_limit,
        insurance_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'legal_entity_credit_scores') }}
    where
        _fivetran_deleted = false
)

select *
from final
