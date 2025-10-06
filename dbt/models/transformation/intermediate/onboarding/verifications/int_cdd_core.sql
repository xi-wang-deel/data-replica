-- int_cdd_core

{{ config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = ['unique_key'],
    tags = ['hourly', 'product']
) }}

with rejection_reasons as (
    select
        cdd.cdd_core_id,
        listagg(distinct rr.description, ', ') as rejection_reasons,
        count(distinct cdd.cdd_rejection_reason_id) as number_rejections
    from
        {{ ref('stg_deel_cdd__cdd_rejection_reasons') }} as cdd
        left join {{ ref('stg_deel_cdd__rejection_reasons') }} as rr
            on cdd.rejection_reason_id = rr.rejection_reason_id
    group by 1
),

documents as (
    select
        cdd.cdd_core_id,
        listagg(distinct cdd.document_type, ', ') as uploaded_documents,
        count(distinct cdd.cdd_document_id) as number_uploaded_documents
    from {{ ref('stg_deel_cdd__cdd_documents') }} as cdd
    group by 1
),

rejection_email as (
    select email_data:entityName as ent_name
    from {{ ref('stg_aws_emails') }}
    where email_template_name = 'CLIENT_CDD_ENTITY_REJECTED'
),

transitioning as (
    select
        legal_entity_id,
        created_at as transitioning_label_created_at
    from {{ ref('stg_deel_cdd__transitioning_legal_entities') }}
),

final as (
    select
        -- core info
        core.cdd_core_id,
        core.organization_id,
        core.legal_entity_id,
        core.contractor_id,
        ent.created_at as legal_entity_created_at,
        core.type,
        core.status,
        core.updated_at,
        core.created_at,
        core.status = 'APPROVED' as is_approved,

        -- supplementals info
        sup.status as cdd_supplementals_status,
        sup.formation_date,
        sup.transaction_monthly_volume,
        sup.is_declaration_confirmed,
        sup.is_person_with_significant_control,

        -- other
        leo.products as legal_entity_products,
        rr.rejection_reasons::varchar as rejection_reasons,
        rr.number_rejections,
        docs.uploaded_documents::varchar as uploaded_documents,
        docs.number_uploaded_documents,
        otcf.flow as organization_cdd_flow,
        re.ent_name is not null as has_first_rejection,
        iff(t.legal_entity_id is not null, true, false) as is_transitioning_legal_entity,
        t.transitioning_label_created_at
    from
        {{ ref('stg_deel_cdd__cdd_core') }} as core
        left join {{ ref('stg_deel_cdd__cdd_supplementals') }} as sup
            on core.cdd_core_id = sup.cdd_core_id
        left join {{ ref('stg_deel_cdd__legal_entity_onboarding_info') }} as leo
            on core.legal_entity_id = leo.legal_entity_id
        left join {{ ref('stg_deel_cdd__organization_to_cdd_flows') }} as otcf
            on core.organization_id = otcf.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as ent
            on core.legal_entity_id = ent.legal_entity_id
        left join rejection_email as re
            on ent.name = re.ent_name
        left join rejection_reasons as rr
            on core.cdd_core_id = rr.cdd_core_id
        left join documents as docs
            on core.cdd_core_id = docs.cdd_core_id
        left join transitioning as t
            on core.legal_entity_id = t.legal_entity_id
)

select *
from final
