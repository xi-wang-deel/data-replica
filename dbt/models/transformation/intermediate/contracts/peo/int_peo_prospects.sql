-- int_peo_prospects

{{
  config(
    materialized = 'table',
    unique_key = 'peo_prospect_id',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select
        pp.peo_prospect_id,
        pp.public_id,
        pp.organization_name,
        pp.contact_name,
        pp.contact_email,
        pp.owned_by_peo_specialist,
        pp.deel_profile_id,
        pp.organization_id,
        poa.services,
        poa.has_epli_insurance,
        iff(array_contains('BENEFITS_ADMIN'::variant, poa.services), true, false) as has_org_opted_in_ghq,
        pp.created_at,
        pp.updated_at,
        case
            when ru.submission_file_id is not null then 'completed'
            when ghq_files.peo_ghq_file_id is not null then 'risk_underwriting_questionnaire'
            when array_size(poa.services) > 0 then 'group_health_questionnaire'
            when prospect_legal_entity.legal_entity_id is not null then 'services_election'
            when pp.deel_profile_id is not null then 'entity_creation'
            else 'not_started'
        end as current_status,
        ru_submission_file.created_at as risk_under_writing_submitted_at,
        ru.created_at as risk_underwriting_started_at,
        ghq_files.created_at as ghq_submitted_at,
        ghq.created_at as ghq_started_at,
        poa.created_at as services_selected_at,
        prospect_legal_entity.created_at as entity_created_at,
        deel_profile.created_at as profile_created_at
    from
        {{ ref('stg_deel_peo__peo_prospects') }} as pp
        left join {{ ref('stg_deel_peo__peo_organization_applications') }} as poa
            on poa.organization_id = pp.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as prospect_legal_entity
            on prospect_legal_entity.legal_entity_id = pp.deel_profile_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on le.public_id = poa.legal_entity_public_id
        left join {{ ref('stg_deel_peo__peo_general_employer_questionnaires') }} as ghq
            on ghq.external_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_peo__peo_ghq_files') }} as ghq_files
            on ghq_files.general_employer_questionnaire_id = ghq.peo_general_employer_questionnaires_id
        left join {{ ref('stg_deel_peo__peo_risk_underwritings') }} as ru
            on ru.external_entity_id = poa.legal_entity_public_id
        left join {{ ref('stg_deel_peo__peo_files') }} as ru_submission_file
            on ru_submission_file.public_id = ru.submission_file_id
        left join {{ ref('stg_deel_public__profile') }} as deel_profile
            on deel_profile.profile_id = pp.deel_profile_id
    qualify row_number() over (partition by pp.organization_id order by pp.created_at) = 1
)

select *
from final
