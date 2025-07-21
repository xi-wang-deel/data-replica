-- int_ic_contracts.sql
{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'contracts',
    tags = ['hourly']
  ) 
}}

with active_work_statements as (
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
    from {{ ref('stg_deel_public__entity_tags') }} as etc
        inner join {{ ref('stg_deel_public__tags') }} as tc
            on etc.tag_id = tc.id
    group by etc.contract_id
),

organization_tags as (
    select
        eto.organization_id,
        array_agg(distinct tagso.name) as organization_level_tags
    from {{ ref('stg_deel_public__entity_tags') }} as eto
        inner join {{ ref('stg_deel_public__tags') }} as tagso
            on eto.tag_id = tagso.id
    group by eto.organization_id
),

profile_tags as (
    select
        etp.profile_id as worker_profile_id,
        array_agg(distinct tp.name) as profile_level_tags
    from {{ ref('stg_deel_public__entity_tags') }} as etp
        inner join {{ ref('stg_deel_public__tags') }} as tp
            on etp.tag_id = tp.id
    group by etp.profile_id
),

multiple_signatures as (
    select
        c.contract_id,
        count(distinct case when s.is_pending = false then s.signature_id end) as number_of_client_signatures_completed,
        count(distinct case when p.profile_type = 'client_temporary' and s.is_pending = false then s.signature_id end) as number_of_external_signers,
        datediff('day', max(s.signed_at), min(s.signed_at)) as days_to_complete_client_signatures
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ ref('stg_deel_amendments__signatures') }} as s
            on c.signature_request_id = s.signature_request_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on s.profile_id = p.profile_id
    where s.profile_type = 'CLIENT'
    group by all
),

ai_sow as (
    select
        contract_id,
        boolor_agg(result_status = 'success') as has_ai_generated_sow
    from {{ ref('stg_deel_public__scope_generations') }}
    group by all
),

contract_creation_approval_policy as (
    select
        ar.external_id as contract_oid,
        boolor_agg(ar.request_status = 'approved') as is_contract_creation_approval_policy_used
    from {{ ref('stg_deel_public__approval_requests') }} as ar
        left join {{ ref('stg_deel_public__approval_policies') }} as ap
            on ar.approval_policy_id = ap.approval_policy_id
    where ap.approval_policy_domain = 'contracts_approval'
    group by all
),

invoicing_policies as (
    select
        ws.contract_id,
        wsp.work_statement_payment_policy_id
    from {{ ref('stg_deel_public__work_statement_payment_policies') }} as wsp
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on
                wsp.work_statement_payment_policy_id = ws.work_statement_payment_policy_id
                and ws.status = 'active'
),

last_month_revenue as (
    select
        contract_id,
        sum(revenue_in_usd) as fee_revenue_last_complete_month
    from {{ ref('fact_revenues_base') }}
    where
        revenue_date between date_trunc('month', dateadd(month, -1, current_date)) and last_day(dateadd(month, -1, current_date))
        and revenue_stream_id in (5, 28, 29) -- Deel Shield Monthly fee, Contractor monthly fee and Contractor Monthly Variable Fee
    group by all
),

first_contract_of_org as (
    select
        contract_id,
        coalesce(
            activated_at::date = first_value(activated_at::date) over (partition by organization_id order by activated_at::date asc),
            false
        ) as is_first_activated_contract_of_organization
    from {{ ref('int_contracts') }}
    where
        activated_at is not null
),

-- Paygo multirate and reporting projects
contract_projects as (
    select
        c.contract_id,
        count(reporting_projects.hourly_report_preset_id) as count_reporting_projects,
        count(multirate_projects.hourly_report_preset_id) as count_multirate_projects
    from {{ ref('int_contracts') }} as c
        left join {{ ref('stg_deel_public__hourly_report_presets') }} as reporting_projects
            on
                c.contract_id = reporting_projects.contract_id
                and reporting_projects.type = 'TRACKING'
        left join {{ ref('stg_deel_public__hourly_report_presets') }} as multirate_projects
            on
                c.contract_id = multirate_projects.contract_id
                and multirate_projects.type = 'RATE'
    group by all
),

-- Type of the profile that created the given contract
contract_creator_profile_type as (
    select
        c.contract_id,
        case
            -- check if the creator profile matches the worker profile (worker created the contract themselves)
            when c.creator_profile_id = c.worker_profile_id then 'worker'
            -- check if the creator profile matches the client profile (client created the contract)
            when c.creator_profile_id = c.client_profile_id then 'contract_responsible_client'
            -- check if the creator profile matches the another client profile (another client from the same organization created the contract)
            when exists (
                select 1 from {{ ref('int_profile') }} as p
                where creator.email = p.email and p.profile_type = 'client'
            ) then 'other_client_of_org'
            -- check if creator_profile_id is null
            when c.creator_profile_id is null then 'null_creator_profile'
            else 'other'
        end as contract_creator_profile_type
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_profile') }} as creator
            on c.creator_profile_id = creator.profile_id
    where c.contract_type_main = 'ic'
),

-- COR deposits
latest_cor_deposit as (
    select
        c.contract_id,
        d.status as cor_deposit_latest_status
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_deposit_liabilities') }} as d
            on c.contract_id = d.contract_id
    where c.is_shielded
    qualify row_number() over (partition by c.contract_id order by d.transacted_date desc) = 1
),

all_cor_deposits as (
    select
        cor_deposits.contract_id,
        s.is_deposit_required as is_cor_deposit_required,
        cor_deposits.cor_deposit_latest_status,
        sum(d.invoice_amount_usd) as cor_total_deposit_amount_usd
    from latest_cor_deposit as cor_deposits
        inner join {{ ref('stg_deel_public__shield_contracts') }} as s
            on cor_deposits.contract_id = s.contract_id
        left join {{ ref('int_deposit_liabilities') }} as d
            on cor_deposits.contract_id = d.contract_id
    group by all
),

-- Upgraded Contracts
contract_upgrades as (
   select
       original_contract_id,
       upgraded_contract_id
   from {{ ref('stg_deel_public__contract_upgrades') }}
   qualify row_number() over (partition by original_contract_id order by created_at desc) = 1
),


base_contracts as (
    select
        -- Fields taken directly from int_contracts
        {{ dbt_utils.star(from=ref('int_contracts'), 
            except=['eor_employee_contract_id', 'eor_employee_contract_oid', 'eor_contract_id', 'eor_id', 'worker_country_id',
                'client_country_id', 'org_country_id', 'eor_team_id', 'payroll_legal_entity_id', 'current_tags', 'national_register_number', 'is_usp_embedded_contract',
                'eor_employee_contract_admin_dash_link', 'eor_signature_on_sow', 'eor_has_work_visa', 'eor_start_date_buffer',
                'time_to_countersign_eor_ea', 'eor_signed_sow_at', 'eor_signed_ea_at', 'eor_expected_pay_date', 'eor_employee_additional_information_reviewed_at',
                'eor_probation_period', 'eor_country_specific_check_items_done', 'job_title', 'worker_name', 'worker_country', 'worker_country_full_name', 'worker_country_common_name',
                'worker_country_official_name', 'worker_country_deel_region', 'worker_country_sub_region',
                'worker_legal_company_name', 'worker_company_country', 'worker_job_title', 'client_country', 'client_country_full_name',
                'client_deel_region', 'client_sub_region', 'client_legal_company_name', 'client_company_country', 'is_salary_insight_match', 'confidence', 'eor_signature_on_ea', 'employment_state_final',
                'employment_country', 'employment_country_full_name', 'employment_country_common_name', 'employment_country_official_name', 'employment_country_deel_region',
                'employment_country_sub_region', 'company_name', 'legal_company_name_clean', 'legal_entity_country_code', 'organization_country_code', 'org_country_full_name',
                'org_country_common_name','org_country_official_name', 'org_country_deel_region', 'org_country_sub_region', 'eor_has_mobility_management_fee_revenue', 'is_abandoned_contract', 'is_healthcare_benefit_offered',
                'is_life_benefit_offered', 'is_pension_benefit_offered', 'is_meal_voucher_offered', 'is_fertility_benefit_offered', 'is_mental_health_benefit_offered', 'is_enrolled_to_healthcare_benefit', 'is_enrolled_to_life_benefit',
                'is_enrolled_to_pension_benefit', 'is_enrolled_to_meal_voucher_benefit', 'is_enrolled_to_fertility_benefit', 'is_enrolled_to_mental_health_benefit', 'is_healthcare_benefit_mandatory', 'is_life_benefit_mandatory',
                'is_pension_benefit_mandatory', 'is_meal_voucher_benefit_mandatory', 'is_fertility_benefit_mandatory', 'is_mental_health_benefit_mandatory' ],relation_alias = 'c')
        }},

        -- IDs
        ip.work_statement_payment_policy_id,

        -- Contract details
        creator_profile.email as contract_creator_email,
        saasfee.amount as contract_price,
        saasfee.type as contract_price_type,
        saasfee.trial_end_at as trial_end_at,
        ccpt.contract_creator_profile_type,
        coalesce(fco.is_first_activated_contract_of_organization, false) as is_first_activated_contract_of_organization,
        coalesce(contract_copies.target_contract_id is not null, true, false) as is_contract_created_via_copy,
        cp.count_reporting_projects,
        cp.count_multirate_projects,

        -- Client fields
        le.name as client_entity_name,
        o.name as client_company_name,
        t.name as client_group,

        -- Payment details
        ws.rate,
        ws.currency,
        ws.scale,

        -- Tags in Admin Platform
        ct.contract_level_tags,
        ot.organization_level_tags,
        pt.profile_level_tags,

        -- Worker Profile Details
        coalesce(worker_profile.name, concat(worker_profile.first_name, worker_profile.middle_name, worker_profile.last_name)) as worker_name,
        screening_sanctions.status as sanctions_screening_status,
        screening_personal.status as personal_kyc_screening_status,

        -- Product/feature activation
        iff(ms.contract_id is not null, true, false) as has_multiple_signatories,
        ms.number_of_client_signatures_completed,
        ms.number_of_external_signers,
        ms.days_to_complete_client_signatures,
        coalesce(ai_sow.has_ai_generated_sow, false) as has_ai_generated_sow,
        coalesce(ccap.is_contract_creation_approval_policy_used, false) as is_contract_creation_approval_policy_used,

        -- COR (Shield)
        shield_aggreements.is_deel_assign as is_cor_lite,
        iff(shield_qa_contractor.contract_id is not null, true, false) as has_worker_filled_shield_qa,
        iff(shield_qa_client.contract_id is not null, true, false) as has_client_filled_shield_qa,
        shield_taxes.prt_value as shield_au_prt_value,
        shield_taxes.super_value as shield_au_super_value,
        shield_taxes.is_prt_applicable as is_shield_au_prt_applicable,
        shield_taxes.is_super_applicable as is_shield_au_super_applicable,
        all_cor_deposits.is_cor_deposit_required,
        all_cor_deposits.cor_total_deposit_amount_usd,
        all_cor_deposits.cor_deposit_latest_status,
        iff(oc.original_contract_id is not null, true, false) as is_old_contract_after_upgrade,
        iff(cu.upgraded_contract_id is not null, true, false) as is_new_contract_after_upgrade,
        iff(cu.upgraded_contract_id is not null and c.termination_id is not null, true, false) as is_old_contract_terminated_after_upgrade,

        -- Revenue
        round(coalesce(lmr.fee_revenue_last_complete_month, 0), 0) as fee_revenue_last_complete_month

    from
        {{ ref('int_contracts') }} as c
        -- Join to staging layer
        left join {{ ref('stg_deel_public__profile') }} as client_profile
            on c.client_profile_id = client_profile.profile_id
        left join {{ ref('stg_deel_public__profile') }} as creator_profile
            on c.creator_profile_id = creator_profile.profile_id
        left join {{ ref('stg_deel_public__profile') }} as worker_profile
            on c.worker_profile_id = worker_profile.profile_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on c.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_public__organizations') }} as o
            on le.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__teams') }} as t
            on c.team_id = t.team_id
        left join {{ ref('stg_deel_public__saas_fees') }} as saasfee
            on
                c.team_id = saasfee.team_id
                and saasfee.type != 'per_equipment'
        left join {{ ref('stg_deel_public__screenings') }} as screening_sanctions
            on
                c.worker_profile_id = screening_sanctions.entity_id
                and screening_sanctions.type = 'sanctionsIO'
                and screening_sanctions.entity_type = 'Profile'
        left join {{ ref('stg_deel_public__screenings') }} as screening_personal
            on
                c.worker_profile_id = screening_personal.entity_id
                and screening_personal.type = 'veriff'
                and screening_personal.entity_type = 'Profile'
        left join {{ ref('stg_deel_public__shield_taxes') }} as shield_taxes
            on c.contract_id = shield_taxes.contract_id
        left join {{ ref('stg_deel_public__shield_questionnaire_assessments') }} as shield_qa_contractor
            on
                c.contract_id = shield_qa_contractor.contract_id
                and shield_qa_contractor.type = 'shield_taxes_contractor'
        left join {{ ref('stg_deel_public__shield_questionnaire_assessments') }} as shield_qa_client
            on
                c.contract_id = shield_qa_client.contract_id
                and shield_qa_client.type = 'shield_taxes_client'
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on c.contract_id = shield_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_agreements') }} as shield_aggreements
            on shield_contracts.shield_agreement_datum_id = shield_aggreements.shield_agreement_id
        left join {{ ref('stg_deel_public__contract_copies') }} as contract_copies
            on c.contract_id = contract_copies.target_contract_id

        -- Join to CTEs
        left join active_work_statements as ws
            on c.contract_id = ws.contract_id
        left join contract_tags as ct
            on c.contract_id = ct.contract_id
        left join organization_tags as ot
            on c.organization_id = ot.organization_id
        left join profile_tags as pt
            on c.worker_profile_id = pt.worker_profile_id
        left join multiple_signatures as ms
            on
                c.contract_id = ms.contract_id
                and ms.number_of_client_signatures_completed > 1 -- this feature is counted as real "multiple" signatories if there is more than 1 client signatory
        left join ai_sow
            on c.contract_id = ai_sow.contract_id
        left join contract_creation_approval_policy as ccap
            on c.contract_oid = ccap.contract_oid
        left join invoicing_policies as ip
            on c.contract_id = ip.contract_id
        left join last_month_revenue as lmr
            on c.contract_id = lmr.contract_id
        left join first_contract_of_org as fco
            on c.contract_id = fco.contract_id
        left join contract_projects as cp
            on c.contract_id = cp.contract_id
        left join contract_creator_profile_type as ccpt
            on c.contract_id = ccpt.contract_id
        left join all_cor_deposits
            on c.contract_id = all_cor_deposits.contract_id
        left join contract_upgrades as cu
           on c.contract_id = cu.upgraded_contract_id
       left join contract_upgrades as oc
           on c.contract_id = oc.original_contract_id
    where c.contract_type_main = 'ic'
),


final as (
    select *
    from base_contracts

)

select *
from final
