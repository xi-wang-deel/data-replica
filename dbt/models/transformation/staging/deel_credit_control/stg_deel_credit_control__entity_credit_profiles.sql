-- stg_deel_credit_control__entity_credit_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    unique_key = 'entity_credit_profile_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::string as entity_credit_profile_id,
        organization_id::string as organization_id,
        legal_entity_id::string as legal_entity_id,
        buyer_id::string as insurance_buyer_id,
        credit_report_metadata_id::string as credit_report_metadata_id,

        -- Strings
        credit_score,
        credit_limit_currency,
        company_status::string as company_status,
        sic_code,
        business_name,
        registered_company_name,
        country,
        vat_registration_number,
        registration_number,

        -- Numerics
        credit_limit,
        insurance_amount,
        days_beyond_term,
        derogatory_legal_findings_count,

        -- Booleans
        case
            when is_active::string = 'Y' then true
            when is_active::string = 'N' then false
        end as is_active,

        is_bankruptcy,
        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from
        {{ source('deel_credit_control', 'entity_credit_profiles') }}
    where
        _fivetran_deleted = false
)

select *
from final
