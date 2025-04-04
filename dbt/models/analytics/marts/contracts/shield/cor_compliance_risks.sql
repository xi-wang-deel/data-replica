-- cor_compliance_risks.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['daily']
  )
}}

-- Get all COR contracts
with cor_contracts as (
    select
        contract_id,
        organization_id,
        worker_profile_id,
        client_legal_entity_id,
        admin_dash_link,
        is_cor_lite,
        coalesce(ic_is_premium_active, false) as ic_is_premium_active,
        is_active_now,
        contract_owning_legal_entity_country,
        client_legal_entity_country,
        worker_tax_residence_country,
        lower(coalesce(job_title_name, job_title_clean, job_title_clean_grouped)) as job_title,
        lower(coalesce(seniority_level, seniority_level_clean)) as seniority_level,
        lower(seniority_name) as seniority_name,
        lower(industry) as industry,
        activated_at,
        deactivated_at
    from {{ ref('int_ic_contracts') }}
    where
        is_shielded
        and organization_id != '3565'
),

-- Get all existing legal entities belonging to a organization of COR worker.
cor_client_entities as (
    select
        c.contract_id,
        c.worker_tax_residence_country,
        l.country_code as client_legal_entity_country_code
    from cor_contracts as c
        left join {{ ref('stg_deel_public__legal_entities') }} as l
            on c.organization_id = l.organization_id
),

-- COR contracts with COR eligibility questions (record exists)
cor_eligibility_questionnaire as (
    select a.contract_id
    from {{ ref('stg_deel_public__assessments') }} as a
        inner join {{ ref('stg_deel_public__assessment_questionnaires') }} as aq
            on a.assessment_questionnaire_id = aq.assessment_questionnaire_id
    where aq.type in ('deel_cor_essentials', 'shield_eligibility')
),

-- Get all contracts that has submitted all necessary compliance docs (there are 3 of them)
compliance_docs_submitted as (
    select c.contract_id
    from cor_contracts as c
        inner join {{ ref('contractor_document_compliance') }} as cdc
            on c.worker_profile_id = cdc.contractor_profile_id
    where cdc.has_met_requirements
),

-- COR contracts on local collection. COR contracts associated with entities where local payment is enabled.
local_collection as (
    select c.contract_id
    from cor_contracts as c
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on c.client_legal_entity_id = le.legal_entity_id
    where le.is_eor_local_payments_enabled
),

final as (
    select
        cor_contracts.*,

        -- Define 4 Risk Categories
        -- COR contracts with COR eligibility questions (record exists)
        coalesce(cor_eligibility_questionnaire.contract_id is not null, false) as is_in_risk_category_1,

        -- Worker tax residence does matches client entity country
        iff(cor_contracts.worker_tax_residence_country = cor_contracts.client_legal_entity_country, true, false) as is_in_risk_category_2,

        -- Prohibited Seniority, Job titles and Industry
        case
            -- Prohibited Senior job titles / Senior levels
            when cor_contracts.seniority_level > 3 then true
            when cor_contracts.job_title ilike any (
                '%founder%', '%chief operations officer%', '%coo%', '%chief financial officer%', '%cfo%', '%chief execuitve officer%',
                '%ceo%', '%officer%', '%chief%', '%board%', '%c-%', '%president%', '%attorney%', '%head%', '%director%', '%cpo%', '%advisor%'
            ) then true

            -- Prohibited job titles
            when
                cor_contracts.job_title ilike any (
                    '%apprentice%', '%traniee%', '%intern%', '%laborer%', '%labourer%', '%driver%', '%medical worker%', '%doctor%',
                    '%nurse%', '%surgeon%', '%paramedic%', '%legal worker%', 'lawyer', '%construction%', '%finance%',
                    '%investment%', '%banking%', '%bank%', '%recruiter%'
                )
                then true

            -- Excluded industries
            when
                cor_contracts.industry ilike any (
                    '%gambling%', '%crypto%', '%casino%', '%lottery%', '%real estate%', '%auditor%',
                    '%accountant%', '%tax advisor%', '%lawyer%', '%notary%', '%financial leas%', '%financial services%', '%lending%', '%invest%',
                    '%money transfer%', '%underwrit%', '%pharma%', '%medical%', '%firearm%', '%law%', '%guns%', '%hotel%', '%airline%',
                    '%cruise%', '%charity%', '%alcohol%', '%tobacco%', '%auction%', '%political%', '%religious%', '%shipping%',
                    '%government%', '%energy%', '%gas%', '%oil%', '%chemical%', '%defense%'
                )
                then true
            else false
        end as is_in_risk_category_3,

        -- Worker is not in an extreme risk country
        iff(
            cor_contracts.worker_tax_residence_country ilike any ('AF', 'CD', 'CU', 'IR', 'IQ', 'LY', 'MM', 'KP', 'SO', 'SS', 'SD', 'SY', 'VE', 'YE'),
            true,
            false
        ) as is_in_risk_category_4,

        -- Other Risks
        -- US specific risk 
        iff(cor_contracts.worker_tax_residence_country = 'US', true, false) as is_worker_in_us,

        -- Contract length
        iff(datediff(year, cor_contracts.activated_at, cor_contracts.deactivated_at) > 1, true, false) as is_contract_older_than_one_year,

        -- Worker tax residency matches any of the client legal entity countries
        max(cor_client_entities.worker_tax_residence_country = cor_client_entities.client_legal_entity_country_code)
            as is_tax_residency_equal_to_any_client_entity_country,

        -- Workers with fully submitted compliance docs
        coalesce(compliance_docs_submitted.contract_id is not null, false) as has_fully_submitted_compliance_docs,

        -- COR contracts associated with entities where local payments is enabled
        coalesce(local_collection.contract_id is not null, false) as has_client_le_with_local_payment
    from cor_contracts
        left join cor_client_entities
            on cor_contracts.contract_id = cor_client_entities.contract_id
        left join compliance_docs_submitted
            on cor_contracts.contract_id = compliance_docs_submitted.contract_id
        left join local_collection
            on cor_contracts.contract_id = local_collection.contract_id
        left join cor_eligibility_questionnaire
            on cor_contracts.contract_id = cor_eligibility_questionnaire.contract_id
    group by all
)

select *
from final
