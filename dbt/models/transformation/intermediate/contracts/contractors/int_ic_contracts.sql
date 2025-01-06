-- int_ic_contracts.sql
{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'contracts',
    tags = ['daily']
  )
}}

-- daily tag for now

with

active_work_statements as (
    select
        contract_id,
        rate,
        currency,
        scale,
        cycle_scale
    from {{ ref('stg_deel_public__work_statements') }}
    where status = 'active'
),

contract_tags as (
    select
        etc.contract_id,
        array_agg(distinct tc.name) as contract_level_tags
    from transformation.stg_deel_public.stg_deel_public__entity_tags as etc
        inner join transformation.stg_deel_public.stg_deel_public__tags as tc
            on etc.tag_id = tc.id
    group by etc.contract_id
),

organization_tags as (
    select
        eto.organization_id,
        array_agg(distinct tagso.name) as organization_level_tags
    from transformation.stg_deel_public.stg_deel_public__entity_tags as eto
        inner join transformation.stg_deel_public.stg_deel_public__tags as tagso
            on eto.tag_id = tagso.id
    group by eto.organization_id
),

profile_tags as (
    select
        etp.profile_id as worker_profile_id,
        array_agg(distinct tp.name) as profile_level_tags
    from transformation.stg_deel_public.stg_deel_public__entity_tags as etp
        inner join transformation.stg_deel_public.stg_deel_public__tags as tp
            on etp.tag_id = tp.id
    group by etp.profile_id
),

base_contracts as (
    select

        -- IDs
        contract.contract_id,
        contract.contract_oid,
        contract.client_legal_entity_id,
        contract.contract_owning_legal_entity_id,
        contract.creator_profile_id,
        contract.team_id,
        contract.organization_id,
        contract.account_id,
        contract.account_owner_id,
        contract.custom_template_id,
        contract.hris_profile_id,
        contract.worker_profile_id,
        contract.worker_user_id,
        contract.client_profile_id,
        contract.client_user_id,
        contract.msa_unique_key,
        contract.msa_contract_id,
        contract.msa_document_id,
        contract.template_id,
        contract.job_title_id,
        contract.seniority_id,
        contract.termination_id,
        contract.termination_reason_id,
        contract.termination_impact_id,


        -- Contract Core Info
        contract.contract_type,
        contract.contract_type_group,
        contract.contract_type_main,
        contract.admin_dash_link,
        contract.status,
        contract.is_active_now,
        contract.name as contract_name,
        contract.contract_state,
        contract.contract_country,
        contract.client_legal_entity_country,
        contract.contract_owning_legal_entity_country,
        coalesce(worker_profile.name, concat(worker_profile.first_name, worker_profile.middle_name, worker_profile.last_name)) as worker_name,
        contract.invited_worker_email,
        worker_profile.profile_type as worker_profile_type,
        contract.worker_signature,
        contract.worker_signed_at,
        client_profile.email as client_email,
        le.name as client_entity,
        o.name as client_organization,
        t.name as client_group,
        contract.client_signature,
        contract.client_signed_at,
        creator_profile.email as contract_creator_email,
        contract.pdf,
        contract.job_title_name,
        seniority.seniority_name,
        contract.description as scope,
        contract.last_status_updated_at,
        contract.created_at,
        contract.created_date_category,
        contract.start_date,
        contract.activated_at,
        contract.deactivated_at,
        contract.expected_end_date as scheduled_termination_date,
        contract.actual_end_date as actual_termination_date,
        contract.end_date, --?
        saasfee.amount as contract_price,
        saasfee.type as contract_price_type,
        saasfee.trial_end_at as trial_end_at,

        -- Payment details
        ws.rate,
        ws.currency,
        ws.scale,
        ws.cycle_scale,

        -- Tags in Admin Platform
        ct.contract_level_tags,
        ot.organization_level_tags,
        pt.profile_level_tags,

        -- Worker Profile Details
        contract.worker_first_name,
        contract.worker_last_name,
        contract.worker_citizen_country,
        contract.worker_residential_country,
        contract.worker_tax_residence_country,
        contract.is_working_remotely,
        contract.worker_created_at,
        contract.worker_email_onboarded_at,
        contract.worker_last_login_at,
        screening_sanctions.status as sanctions_screening_status,
        screening_personal.status as personal_kyc_screening_status


    from
        {{ ref('int_contracts') }} as contract
        -- Join to staging layer
        left join {{ ref('stg_deel_public__profile') }} as client_profile
            on contract.client_profile_id = client_profile.profile_id
        left join {{ ref('stg_deel_public__profile') }} as creator_profile
            on contract.creator_profile_id = creator_profile.profile_id
        left join {{ ref('stg_deel_public__profile') }} as worker_profile
            on contract.worker_profile_id = worker_profile.profile_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on contract.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_public__organizations') }} as o
            on le.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__teams') }} as t
            on contract.team_id = t.team_id
        left join {{ ref('stg_deel_public__saas_fees') }} as saasfee
            on
                contract.team_id = saasfee.team_id
                and saasfee.type != 'per_equipment'
        left join {{ ref('stg_deel_public__seniority') }} as seniority
            on contract.seniority_id = seniority.seniority_id
        left join {{ ref('stg_deel_public__screenings') }} as screening_sanctions
            on
                contract.worker_profile_id = screening_sanctions.entity_id
                and screening_sanctions.type = 'sanctionsIO'
                and screening_sanctions.entity_type = 'Profile'
        left join {{ ref('stg_deel_public__screenings') }} as screening_personal
            on
                contract.worker_profile_id = screening_personal.entity_id
                and screening_personal.type = 'veriff'
                and screening_personal.entity_type = 'Profile'

        -- Join to CTEs
        left join active_work_statements as ws
            on contract.contract_id = ws.contract_id
        left join contract_tags as ct
            on contract.contract_id = ct.contract_id
        left join organization_tags as ot
            on contract.organization_id = ot.organization_id
        left join profile_tags as pt
            on contract.worker_profile_id = pt.worker_profile_id
),


final as (
    select *
    from base_contracts

)

select *
from final
