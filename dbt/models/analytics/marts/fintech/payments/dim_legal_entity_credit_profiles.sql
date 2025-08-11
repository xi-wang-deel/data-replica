-- dim_legal_entity_credit_profiles

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
) }}

with final as (
    select
        entity_credit_profile_id,
        organization_id,
        legal_entity_id,
        insurance_buyer_id,
        credit_report_metadata_id,

        -- Strings
        credit_score_cleaned,
        credit_limit_currency,
        company_status,
        sic_code,
        business_name,
        registered_company_name,
        country,
        vat_registration_number,
        registration_number,

        -- Numerics
        conversion_rate,
        credit_limit,
        credit_limit_usd,
        insurance_amount,
        days_beyond_term,
        derogatory_legal_findings_count,
        credit_score_index,
        previous_credit_score_cleaned,
        days_since_previous_score,

        -- Booleans
        is_active,
        is_bankruptcy,
        is_current_score,
        is_first_score,

        -- Timestamps
        created_at,
        updated_at,
        dbt_valid_from,
        dbt_valid_to
    from {{ ref('int_legal_entity_credit_profiles') }}
)

select *
from final
