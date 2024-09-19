-- dim_organization_all_document_status.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'dim_organization_document_status_id',
    tags = ['hourly', 'documents', 'onboarding']
) }}

with resolved_legal_entity as (
    select
        legal_entity.legal_entity_id,
        legal_entity.legal_entity_country,
        legal_entity.name as legal_entity_name,
        document_requirement.name as document_name,
        org.organization_id as organization_id,
        org.name as organization_name,
        document_compliance.legal_entity_document_submissions_id as document_compliance_id,
        coalesce(document_compliance.status, 'REQUESTED') as document_compliance_status,
        child_document_compliance.status as child_document_compliance_status,
        coalesce(payroll_setting.has_embedded_payroll_enabled, false) as embedded_payroll_enabled,
        document_compliance.created_at as submitted_at,
        document_requirement.is_submission_required,
        document_requirement.is_approval_required,
        document_requirement.legal_entity_document_requirements_id,
        document_requirement.legal_entity_document_requirements_oid,
        document_requirement.created_at as requested_at,
        document_requirement.applicable_at as legal_entity_document_requirements_applicable_stage,
        document_compliance.reviewed_at as reviewed_at
    from {{ ref("stg_deel_public__legal_entities") }} as legal_entity
        cross join {{ ref("stg_deel_public__legal_entity_document_requirements") }} as document_requirement
        inner join {{ ref("base_organization") }} as org
            on
                legal_entity.organization_id = org.organization_id
                and org.is_global_payroll_enabled
        inner join {{ ref("stg_deel_employment__payroll_settings") }} as payroll_setting
            on
                legal_entity.legal_entity_id = payroll_setting.payroll_legal_entity_id
                and payroll_setting.is_payroll_entity_setting_active
                and payroll_setting.is_latest_payroll_setting
        left join {{ ref("stg_deel_public__legal_entity_document_submissions") }} as document_compliance
            on
                legal_entity.legal_entity_id = document_compliance.legal_entity_id
                and document_requirement.legal_entity_document_requirements_id = document_compliance.legal_entity_document_requirement_id
                and document_compliance.archived_at is null
        left join {{ ref("stg_deel_public__legal_entity_document_requirement_locations") }} as document_requirement_location
            on
                document_compliance.legal_entity_document_submissions_id is null
                and document_requirement.legal_entity_document_requirements_id = document_requirement_location.legal_entity_document_requirement_id
        left join {{ ref("stg_deel_public__legal_entity_document_submissions") }} as child_document_compliance
            on
                document_compliance.legal_entity_document_submissions_id = child_document_compliance.parent_legal_entity_document_submission_id
                and child_document_compliance.archived_at is null
    where (
        document_compliance.legal_entity_document_submissions_id is not null
        or (
            document_requirement.disabled_at is null
            and not exists (
                select 1
                from
                    {{ ref("stg_deel_public__legal_entity_document_unsolicited_submissions") }} as unsolicited_submission
                where
                    (
                        unsolicited_submission.legal_entity_id = legal_entity.legal_entity_id
                        and unsolicited_submission.legal_entity_document_requirement_id = document_requirement.legal_entity_document_requirements_id
                    )
            )
            and (legal_entity.onboarding_completed_at is null or not document_requirement.is_hidden_for_onboarded_legal_entities)
            and (
                document_requirement.published_at is not null
                and (document_requirement.target_entities = 'ALL' or payroll_setting.created_at >= document_requirement.published_at)
            )
        )
        and (document_requirement_location.country is null or (
            legal_entity.address is not null and document_requirement_location.country = (parse_json(legal_entity.address):country::string)
            and (
                document_requirement_location.province is null
                or document_requirement_location.province = (parse_json(legal_entity.address):province::string)
            )
        ))
        and (
            array_size(document_requirement.payroll_provider_settings) = 0
            or (
                (
                    legal_entity.was_onboarded_with_existing_payroll_provider
                    and array_contains('EXISTING'::variant, document_requirement.payroll_provider_settings)
                )
                or (
                    not legal_entity.was_onboarded_with_existing_payroll_provider
                    and array_contains('NOT_EXISTING'::variant, document_requirement.payroll_provider_settings)
                )
            )
        )
        and (
            (payroll_setting.has_embedded_payroll_enabled and document_requirement.product_type = 'EMBEDDED_PAYROLL')
            or (
                payroll_setting.experience_type = 'GP'
                and not payroll_setting.has_embedded_payroll_enabled
                and document_requirement.product_type = 'GLOBAL_PAYROLL'
            )
        )
        and document_requirement.applicable_at in ('ANYTIME', 'BEFORE_FIRST_PAYROLL')
        and (
            document_compliance.legal_entity_document_requirement_id is null
            or document_compliance.parent_legal_entity_document_submission_id is null
            or document_compliance.status != 'REJECTED'
        )
    )
    qualify
        row_number()
            over (
                partition by legal_entity.legal_entity_id, document_requirement.legal_entity_document_requirements_id
                order by document_compliance.parent_legal_entity_document_submission_id asc nulls last, document_compliance.created_at desc
            )
        = 1
),

requested_documents as (
    select
        resolved_legal_entity.document_name,
        resolved_legal_entity.document_compliance_status,
        resolved_legal_entity.legal_entity_document_requirements_applicable_stage as time_to_be_submitted,
        resolved_legal_entity.requested_at,
        resolved_legal_entity.submitted_at,
        resolved_legal_entity.reviewed_at,
        resolved_legal_entity.legal_entity_id,
        resolved_legal_entity.legal_entity_name,
        resolved_legal_entity.legal_entity_country,
        resolved_legal_entity.organization_id,
        resolved_legal_entity.organization_name,
        resolved_legal_entity.is_approval_required,
        resolved_legal_entity.is_submission_required
    from resolved_legal_entity
    where ((
        resolved_legal_entity.document_compliance_status = 'REQUESTED'
        and (
            resolved_legal_entity.child_document_compliance_status is null
            or resolved_legal_entity.child_document_compliance_status != 'AWAITING_REVIEW'
        )
    )
    or (resolved_legal_entity.child_document_compliance_status = 'AWAITING_REVIEW'))
),

submitted_docs as (
    select distinct
        ds.legal_entity_document_requirements_name as document_name,
        ds.status as document_compliance_status,
        ds.legal_entity_document_requirements_applicable_stage as time_to_be_submitted,
        ds.legal_entity_document_requirements_published_at as requested_at,
        ds.legal_entity_document_submission_created_at as submitted_at,
        ds.reviewed_at,
        ds.legal_entity_id,
        dle.name as legal_entity_name,
        ds.legal_entity_document_requirement_locations_country as legal_entity_country,
        ds.organization_id,
        dor.name as organization_name,
        ds.is_approval_required,
        ds.is_submission_required
    from {{ ref("dim_organization_document_status") }} as ds
        left join {{ ref("stg_deel_public__legal_entities") }} as dle
            on ds.legal_entity_id = dle.legal_entity_id
        left join {{ ref("base_organization") }} as dor
            on dle.organization_id = dor.organization_id
    where ds.archived_at is null
),

union_cte as (
    select * from requested_documents
    union
    select * from submitted_docs
    qualify
        row_number()
            over (
                -- this filters out instances where the same document has multiple statuses
                partition by organization_id, document_name, legal_entity_name
                order by decode(document_compliance_status, 'APPROVED', 1, 'REJECTED', 2, 3)
            )
        = 1
),

entities as (
    select
        legal_entity_id,
        created_at
    from {{ ref("dim_legal_entity") }}
),

final as (
    select
        uc.*,
        e.created_at as entity_created_at,
        {{ dbt_utils.generate_surrogate_key(['uc.organization_id', 'uc.legal_entity_id', 'uc.document_name', 'uc.document_compliance_status']) }}
            as unique_key
    from union_cte as uc
        left join entities as e on uc.legal_entity_id = e.legal_entity_id
    -- this filters out instances where the same document has multiple submission datetimes
    qualify row_number() over (partition by uc.organization_id, uc.document_name, uc.legal_entity_name order by uc.requested_at desc) = 1
)

select * from final
