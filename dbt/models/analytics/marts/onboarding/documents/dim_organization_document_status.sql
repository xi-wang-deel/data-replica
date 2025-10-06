-- dim_organization_document_status.sql


{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'dim_organization_document_status_id',
    tags = ['hourly', 'documents'],
) }}

with first_payroll as (
    select
        payroll_legal_entity_id,
        min(payroll_event_created_at) as first_payroll_at,
        min(case when payroll_event_type = 'REGULAR' then payroll_event_created_at end) as first_regular_payroll_at
    from {{ ref('int_payroll_events') }}
    group by payroll_legal_entity_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
        "le.organization_id",
        "leds.legal_entity_document_submissions_id",
        "ledr.legal_entity_document_requirements_id",
        "ledrl.legal_entity_document_requirement_locations_id",
        "ledsc.legal_entity_document_submission_checks_id",
        "ledrc.legal_entity_document_requirement_checks_id",
        "ledsf.file_id"
        ]) }} as dim_organization_document_status_id,
        le.organization_id,
        le.legal_entity_id,
        le.created_at as legal_entity_created_at,
        ledr.applicable_at as legal_entity_document_requirements_applicable_stage,
        ledr.created_at as legal_entity_document_requirements_created_at,
        ledr.enabled_submitters,
        ledr.is_approval_required,
        ledr.is_submission_required,
        ledr.legal_entity_document_requirements_id,
        ledr.name as legal_entity_document_requirements_name,
        ledr.ownership_email as legal_entity_document_requirements_ownership_email,
        ledr.product_type as legal_entity_document_requirements_product_type,
        ledr.published_at as legal_entity_document_requirements_published_at,
        ledr.target_entities,
        ledr.template_file_id as legal_entity_document_requirements_template_file_id,
        ledrc.created_at as legal_entity_document_requirement_checks_created_at,
        ledrc.description as legal_entity_document_requirement_checks_description,
        ledrc.legal_entity_document_requirement_checks_id,
        ledrl.country as legal_entity_document_requirement_locations_country,
        ledrl.legal_entity_document_requirement_locations_id,
        ledrl.province as legal_entity_document_requirement_locations_province,
        leds.created_at as legal_entity_document_submission_created_at,
        leds.legal_entity_document_submissions_id,
        leds.legal_entity_document_submissions_oid,
        leds.rejection_reason,
        leds.reviewed_by_user_id,
        leds.status,
        leds.ai_review_result[0]::varchar as ai_review_result,
        leds.submission_reason,
        leds.submitted_by_profile_id,
        leds.source as submission_source,
        ledsc.check_type,
        ledsc.description as legal_entity_document_submission_checks_description,
        ledsc.is_checked,
        ledsc.legal_entity_document_submission_checks_id,
        ledsc.created_at as legal_entity_document_submission_checks_created_at,
        ledsf.file_id,
        fp.first_payroll_at,
        fp.first_regular_payroll_at,
        leds.archived_at,
        leds.reviewed_at,
        case
            when ledr.target_entities = upper('only_new') then datediff(days, legal_entity_created_at, legal_entity_document_submission_created_at)
            when
                ledr.target_entities = upper('all')
                then datediff(days, legal_entity_document_requirements_published_at, legal_entity_document_submission_created_at)
        end as days_to_upload,
        datediff(days, legal_entity_document_submission_created_at, legal_entity_document_submission_checks_created_at) as days_to_check,
        case
            when
                legal_entity_document_requirements_applicable_stage = upper('before_first_payroll')
                and (legal_entity_document_submission_created_at < fp.first_payroll_at)
                then true
            when
                legal_entity_document_requirements_applicable_stage = upper('before_first_payroll')
                and (legal_entity_document_submission_created_at > fp.first_payroll_at)
                then false
            when legal_entity_document_requirements_applicable_stage = upper('anytime') then null
        end as was_uploaded_in_time

    from {{ ref('stg_deel_public__legal_entities') }} as le
        inner join {{ ref('stg_deel_public__legal_entity_document_submissions') }} as leds
            on le.legal_entity_id = leds.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entity_document_requirements') }} as ledr
            on leds.legal_entity_document_requirement_id = ledr.legal_entity_document_requirements_id
        left join {{ ref('stg_deel_public__legal_entity_document_requirement_checks') }} as ledrc
            on ledr.legal_entity_document_requirements_id = ledrc.legal_entity_document_requirement_id
        left join {{ ref('stg_deel_public__legal_entity_document_requirement_locations') }} as ledrl
            on ledr.legal_entity_document_requirements_id = ledrl.legal_entity_document_requirement_id
        left join {{ ref('stg_deel_public__legal_entity_document_submission_checks') }} as ledsc
            on leds.legal_entity_document_submissions_id = ledsc.legal_entity_document_submission_id
        left join {{ ref('stg_deel_public__legal_entity_document_submission_files') }} as ledsf
            on leds.legal_entity_document_submissions_id = ledsf.legal_entity_document_submission_id
        left join first_payroll as fp
            on le.legal_entity_id = fp.payroll_legal_entity_id
    where le.organization_id is not null
)

select *
from final
