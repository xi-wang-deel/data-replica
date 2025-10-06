-- stg_deel_public__legal_entity_document_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_document_requirements_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_document_requirements_id,
        oid as legal_entity_document_requirements_oid,
        template_file_id,

        -- Strings
        name,
        description,
        reference_url,
        ownership_name,
        ownership_email,
        product_type,
        applicable_at,
        enabled_submitters,
        target_entities,

        -- Numerics

        -- Booleans
        requires_approval as is_approval_required,
        requires_submission as is_submission_required,
        hidden_for_onboarded_legal_entities as is_hidden_for_onboarded_legal_entities,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        published_at::timestamp_tz as published_at,
        disabled_at::timestamp_tz as disabled_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('payroll_provider_settings') }} as payroll_provider_settings
    from {{ source('deel_public_stream', 'legal_entity_document_requirements') }}
    where
        "_meta/op" != 'd'
)

select *
from final
