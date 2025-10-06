-- dim_mobility_document_types

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'document_type_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        document_type_id,
        document_type_name,
        country,
        support_type,
        estimated_timeline,
        validity,
        fee_currency,
        fee,
        uscis_filing_addresses,
        classification_description,
        visa_requirements,
        sector,
        salary_currency,
        maximum_timeline,
        minimum_timeline,
        is_available_to_sponsor,
        visa_supports_eor,
        visa_supports_standalone,
        visa_supports_self_sponsored,
        country_eor_visa_supports,
        country_standalone_visa_supports,
        country_self_sponsor_visa_supports,
        created_at,
        updated_at,
        _fivetran_synced,
        fees_json
    from {{ ref('stg_deel_mobility__document_types') }}
)

select *
from final
