-- stg_deel_public__equity_grants.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as equity_grant_id,
        equity_grant_profile_id,
        reference_id,

        -- Strings
        tax_jurisdiction_when_granted as tax_jurisdiction_country_when_granted,
        current_tax_jurisdiction as current_tax_jurisdiction_country,
        eor_relationship,
        equity_grant_type,
        verification_status,
        grant_currency,


        -- Numerics
        quantity,
        exercise_price,
        fmv_when_granted,

        -- Booleans
        archived as is_archived,


        -- Dates
        vesting_start_date,
        first_vesting_event_date,
        grant_date,
        option_expiration as option_expiration_date,

        -- Timestamps
        archived_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'equity_grants') }}
    where _fivetran_deleted = false
)

select *
from final
