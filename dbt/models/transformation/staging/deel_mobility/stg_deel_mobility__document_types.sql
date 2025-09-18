-- stg_deel_mobility__document_types.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}


with source as (
    select
        *
        exclude (support_type, requirements, uscis_filing_addresses) rename (id as document_type_id),
        {{ fivetran_estuary_variant_mapping('uscis_filing_addresses') }} as uscis_filing_addresses,
        {{ fivetran_estuary_variant_mapping('support_type') }} as support_type,
        {{ fivetran_estuary_variant_mapping('requirements') }} as requirements
    from {{ source('deel_mobility_stream', 'document_types') }}
    where "_meta/op" != 'd'
),

country_support as (
    select
        country_code,
        count_if(array_contains('EOR'::variant, support_type)) as country_eor_visa_supports,
        count_if(array_contains('STANDALONE'::variant, support_type)) as country_standalone_visa_supports,
        count_if(array_contains('SELF_SPONSORED'::variant, support_type)) as country_self_sponsor_visa_supports
    from source
    group by country_code
),

requirements as (
    select
        s.document_type_id,
        f.value:requirement::string as visa_requirements,
        f.value:sector::string as sector,
        f.value:timeline:max::float as maximum_timeline,
        f.value:timeline:min::float as minimum_timeline,
        f.value:salary:currency::string as salary_currency,
        f.value:salary:min::float as salary_minimum,
        f.value:fees as fees_json
    from
        source as s,
        lateral flatten(input => s.requirements) as f
    qualify row_number() over (partition by s.document_type_id order by salary_minimum) = 1
),

final as (
    select
        -- IDs
        source.document_type_id,

        -- Strings
        source.name as document_type_name,
        source.country_code as country,
        source.support_type::array as support_type,
        source.estimated_timeline,
        source.validity,
        source.fee_currency,
        source.fee,
        source.uscis_filing_addresses,
        source.classification_description,
        requirements.visa_requirements,
        requirements.sector,
        requirements.salary_currency,

        -- Numerics
        requirements.maximum_timeline,
        requirements.minimum_timeline,
        country_support.country_eor_visa_supports,
        country_support.country_standalone_visa_supports,
        country_support.country_self_sponsor_visa_supports,

        -- Booleans
        source.is_available_to_sponsor,
        array_contains('EOR'::variant, source.support_type) as visa_supports_eor,
        array_contains('STANDALONE'::variant, source.support_type) as visa_supports_standalone,
        array_contains('SELF_SPONSORED'::variant, source.support_type) as visa_supports_self_sponsored,

        -- Timestamps
        source.created_at::timestamp_tz as created_at,
        source.updated_at::timestamp_tz as updated_at,
        source._record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        requirements.fees_json

    from source
        left join requirements
            on source.document_type_id = requirements.document_type_id
        left join country_support
            on source.country_code = country_support.country_code
)

select * from final
