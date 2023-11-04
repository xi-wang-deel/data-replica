-- dim_organization_document_status.sql


{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'dim_organization_document_status_id',
    tags = ['daily', 'product'],
) }}

with final as (
    select
        {{ dbt_utils.surrogate_key([
        "le.organization_id",
        "leds.legal_entity_document_submissions_id",
        "ledr.legal_entity_document_requirements_id",
        "ledrl.legal_entity_document_requirement_locations_id",
        "ledsc.legal_entity_document_submission_checks_id",
        "ledrc.legal_entity_document_requirement_checks_id"
        ]) }} as dim_organization_document_status_id,
        le.organization_id,
        leds.legal_entity_document_submissions_id,
        ledr.legal_entity_document_requirements_id,
        ledrl.legal_entity_document_requirement_locations_id,
        ledsc.legal_entity_document_submission_checks_id,
        ledrc.legal_entity_document_requirement_checks_id,
        ledrc.description as legal_entity_document_requirement_checks_description,
        ledrc.created_at as legal_entity_document_requirement_checks_created_at,
        ledrl.country as legal_entity_document_requirement_locations_country,
        ledrl.province as legal_entity_document_requirement_locations_province,
        ledr.template_file_id as legal_entity_document_requirements_template_file_id,
        ledr.name as legal_entity_document_requirements_name,
        ledr.product_type as legal_entity_document_requirements_product_type,
        ledr.ownership_email as legal_entity_document_requirements_ownership_email,
        ledr.is_approval_required,
        ledr.is_submission_required,
        ledr.enabled_submitters,
        ledr.target_entities,
        ledr.applicable_at as legal_entity_document_requirements_applicable_stage,
        ledr.published_at as legal_entity_document_requirements_published_at,
        ledsc.description as legal_entity_document_submission_checks_description,
        ledsc.check_type,
        ledsc.is_checked,
        ledsf.file_id,
        leds.reviewed_by_user_id,
        leds.submitted_by_profile_id,
        leds.submission_reason,
        leds.rejection_reason,
        leds.status,
        leds.created_at as legal_entity_document_submission_created_at

    from {{ ref("stg_deel_public__legal_entities") }} as le
        inner join {{ ref("stg_deel_public__legal_entity_document_submissions") }} as leds
            on le.legal_entity_id = leds.legal_entity_id
        left join {{ ref("stg_deel_public__legal_entity_document_requirements") }} as ledr
            on leds.legal_entity_document_requirement_id = ledr.legal_entity_document_requirements_id
        left join {{ ref("stg_deel_public__legal_entity_document_requirement_checks") }} as ledrc
            on ledr.legal_entity_document_requirements_id = ledrc.legal_entity_document_requirement_id
        left join {{ ref("stg_deel_public__legal_entity_document_requirement_locations") }} as ledrl
            on ledr.legal_entity_document_requirements_id = ledrl.legal_entity_document_requirement_id
        left join {{ ref("stg_deel_public__legal_entity_document_submission_checks") }} as ledsc
            on leds.legal_entity_document_submissions_id = ledsc.legal_entity_document_submission_id
        left join {{ ref("stg_deel_public__legal_entity_document_submission_files") }} as ledsf
            on leds.legal_entity_document_submissions_id = ledsf.legal_entity_document_submission_id
    where le.organization_id is not null
)

select *
from final
