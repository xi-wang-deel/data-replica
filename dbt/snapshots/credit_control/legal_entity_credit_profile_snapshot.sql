{% snapshot legal_entity_credit_profile_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'deel_credit_control',
    unique_key = 'legal_entity_id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

with final as (
	select
   		-- IDs
        entity_credit_profile_id,
        organization_id,
        legal_entity_id,
        insurance_buyer_id,
        credit_report_metadata_id,

        -- Strings
        credit_score,
        is_credit_score_numeric,
        numerical_credit_score,
        letter_credit_score,
        credit_limit_currency,
        company_status,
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
        is_active,
        is_bankruptcy,
        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
	from {{ ref('stg_deel_credit_control__entity_credit_profiles') }}
)

select *
from final
	
{% endsnapshot %}