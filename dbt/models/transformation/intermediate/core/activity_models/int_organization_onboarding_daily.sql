-- int_organization_onboarding_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}


with date_base as ( -- import month values for date spine
    select distinct date_trunc(day, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

active_org_ranges as ( -- get start and end date for each organization
    select
        organization_id,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from {{ ref('int_organization_revenue_daily') }}
    where organization_id != 'no_organization_attributed'
    group by all
    having
        sum(saas_revenue_usd) > 0
        or sum(service_revenue_usd) > 0

    union all

    select
        organization_id,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from {{ ref('int_organization_contracts_daily') }}
    where organization_id != 'no_organization_attributed'
    group by all
    having sum(contracts_active_daily) > 0
),

combined_org_ranges as ( -- grouping the start and end date for each organization
    select
        organization_id,
        min(start_date) as start_date,
        max(end_date) as end_date
    from active_org_ranges
    group by all
),

background_checks_created_agg as (-- aggregating the number of requested background checks for each organization by date
    select
        created_at::date as date,
        organization_id,
        count(distinct background_check_id) as num_background_checks
    from
        {{ ref('stg_deel_verifications__background_checks') }}
    group by
        1, 2
),

active_contracts_with_bgc_agg as (-- aggregating the number of active cases with bgc by organization and date
    select
        cont_act.date,
        cont_act.organization_id,
        count(distinct case when cont_act.is_active_on_date then cont_act.contract_id end) as active_contracts,
        count(distinct case when cont_act.is_active_on_date and background_checks.background_check_id is not null then cont_act.contract_id end)
            as active_contracts_with_bgc
    from
        {{ ref('int_contract_activity_daily') }} as cont_act
        left join {{ ref('stg_deel_verifications__background_checks') }} as background_checks
            on
                cont_act.contract_oid = background_checks.contract_oid
                and
                cont_act.date >= background_checks.created_at::date
    group by
        1, 2
),

background_checks_adoption as (
    select
        date,
        organization_id
    from {{ ref('int_background_checks_daily_adoption') }}
    where bgc_name = 'background_checks'
    group by 1, 2
    having count(distinct case when has_background_check then contract_oid end) > 0
),

custom_documents_created_agg as (-- aggregating the number of created custom documents for each organization by date
    select
        created_at::date as date,
        organization_id,
        count(distinct worker_document_requirement_id) as num_custom_documents
    from
        {{ ref('int_worker_document_requirements_templates') }}
    group by
        1, 2
),

svf_files_created_agg as (-- aggregating the number of created secure vault files for each organization by date
    select
        p_files.created_at::date as date,
        coalesce(c_files.organization_id, prof.organization_id) as organization_id,
        count(distinct p_files.file_id) as num_sv_files,
        count(distinct case when c_files.file_id is not null then p_files.file_id end) as num_client_sv_files,
        count(distinct case when w_files.file_id is not null then p_files.file_id end) as num_worker_sv_files
    from
        {{ ref('stg_deel_public__files') }} as p_files
        left join {{ ref('stg_deel_public__organization_secure_vault_files') }} as c_files
            on p_files.file_id = c_files.file_id
        left join {{ ref('stg_deel_public__hris_profile_secure_vault_files') }} as w_files
            on p_files.file_id = w_files.file_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as prof
            on w_files.hris_profile_id = prof.hris_profile_id
    where coalesce(c_files.organization_id, prof.organization_id) is not null
    group by 1, 2
),

registration_submission_agg as (-- aggregating the number of submitted registration documents for each organization by date
    select
        ledsb.created_at::date as date,
        entities.organization_id,
        count(distinct ledsb.legal_entity_document_submissions_id) as num_registration_submissions
    from
        {{ ref('stg_deel_public__legal_entities') }} as entities
        inner join {{ ref('stg_deel_public__legal_entity_document_submissions') }} as ledsb
            on entities.legal_entity_id = ledsb.legal_entity_id
    group by
        1, 2
),

termination_reasons_created_agg as (-- aggregating the number of created termination reasons for each organization by date
    select
        created_at::date as date,
        organization_id,
        count(distinct custom_termination_reason_id) as num_termination_reasons
    from
        {{ ref('stg_deel_public__custom_termination_reasons') }}
    group by
        1, 2
),

termination_letters_created_agg as (-- aggregating the number of created termination reasons for each organization by date
    select
        ic_termination_letter_created_at::date as date,
        organization_id,
        count(distinct ic_termination_letter_id) as num_termination_letters
    from
        {{ ref('int_contract_terminations') }}
    where contract_type_main = 'ic'
    group by
        1, 2
),

onboarding_revenue_agg as (-- total revenue from mobility services and background checks
    select
        organization_id,
        revenue_date as date,
        sum(revenue_in_usd) as onboarding_revenue_usd,
        sum(case when revenue_stream_id in (38, 39) then revenue_in_usd end) as mobility_revenue_usd,
        sum(case when revenue_stream_id = 44 then revenue_in_usd end) as bgc_revenue_usd
    from
        {{ ref('fact_revenues_base') }}
    where
        organization_id is not null
        and
        revenue_stream_id in (38, 39, 44)
    group by
        1, 2
),

application_case_types as (
    select distinct cases.case_type_id
    from
        {{ ref('stg_deel_mobility__cases') }} as cases
        left join {{ ref('stg_deel_mobility__case_types') }} as types
            on cases.case_type_id = types.case_type_id
        left join {{ ref('stg_deel_mobility__processes') }} as processes
            on cases.case_id = processes.case_id
        left join {{ ref('stg_deel_mobility__process_types') }} as p_types
            on processes.process_type_id = p_types.process_type_id
    where contains(lower(p_types.process_type_name), 'application')
),

completed_cases as (
    select distinct case_id
    from {{ ref('stg_deel_mobility__cases') }}
    where
        closure_reason_type is null
        and new_case_id is null
        and closed_at is not null
),

mobility_cases_created_agg as (-- number of created cases on mobility product by org and date, making a distinction between sponsored and non sponsored cases
    select
        orgs.organization_id,
        cases.created_at::date as date,
        count(distinct cases.case_id) as number_cases,
        count(
            distinct case when types.case_type_name in ('SPONSORED_VISA_APPLICATION', 'PRE_HIRE_SPONSORSHIP_VISA_APPLICATION') then cases.case_id end
        ) as sponsored_cases,
        number_cases - sponsored_cases as non_sponsored_cases,
        count(
            distinct case when act.case_type_id is not null then cases.case_id end
        ) as visa_cases,
        number_cases - visa_cases as non_visa_cases,
        count(
            distinct case
                when
                    com.case_id is not null
                    then cases.case_id
            end
        ) as completed_cases,
        count(
            distinct case
                when
                    com.case_id is not null
                    and types.case_type_name in ('SPONSORED_VISA_APPLICATION', 'PRE_HIRE_SPONSORSHIP_VISA_APPLICATION')
                    then cases.case_id
            end
        ) as completed_sponsored_cases,
        completed_cases - completed_sponsored_cases as completed_non_sponsored_cases,
        count(
            distinct case
                when
                    com.case_id is not null
                    and act.case_type_id is not null
                    then cases.case_id
            end
        ) as completed_visa_cases,
        completed_cases - completed_visa_cases as completed_non_visa_cases
    from
        {{ ref('stg_deel_mobility__cases') }} as cases
        left join {{ ref('stg_deel_mobility__case_types') }} as types
            on cases.case_type_id = types.case_type_id
        left join {{ ref('stg_deel_public__organizations') }} as orgs
            on cases.organization_id = orgs.organization_uuid
        left join application_case_types as act
            on types.case_type_id = act.case_type_id
        left join completed_cases as com
            on cases.case_id = com.case_id
    group by
        1, 2
),

nda_dpa_organizations as (
    select
        organization_id,
        created_at::date as date,
        count(distinct case when deel_template_type = 'NDA' then worker_document_requirement_id end) as number_ndas,
        count(distinct case when deel_template_type = 'DPA' then worker_document_requirement_id end) as number_dpas
    from {{ ref('int_worker_document_requirements_templates') }}
    where deel_template_type in ('NDA', 'DPA')
    group by
        1, 2
),

active_org_date_spine as ( -- cross join date_spine with organization ids
    select
        date_base.date as date,
        'plt' as primary_product_code,
        cor.organization_id
    from date_base
        inner join combined_org_ranges as cor
            on date_base.date between cor.start_date and cor.end_date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['active_org_date_spine.date',
                                             'active_org_date_spine.organization_id',
                                             'active_org_date_spine.primary_product_code']) }} as unique_key,
        active_org_date_spine.date as reporting_date,
        active_org_date_spine.organization_id::varchar as organization_id,
        active_org_date_spine.primary_product_code,

        -- overall revenue
        coalesce(plat_rev.onboarding_revenue_usd, 0) as onboarding_services_revenue_usd,
        coalesce(
            sum(plat_rev.onboarding_revenue_usd)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_onboarding_services_revenue_usd,

        -- background_checks
        coalesce(bgc_ad.num_background_checks, 0) as count_background_checks,
        coalesce(
            sum(bgc_ad.num_background_checks)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_background_checks,
        coalesce(bgc_contracts.active_contracts_with_bgc, 0) as active_contracts_with_background_checks,
        coalesce(round(div0(bgc_contracts.active_contracts_with_bgc, bgc_contracts.active_contracts), 1), 0)
            as pctg_active_contracts_with_background_checks,

        -- background checks revenue
        coalesce(plat_rev.bgc_revenue_usd, 0) as background_checks_revenue_usd,
        coalesce(
            sum(plat_rev.bgc_revenue_usd)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_background_checks_revenue_usd,

        --background checks adoption
        bgc_gd.organization_id is not null as is_background_checks_adopted,
        total_background_checks_revenue_usd > 0 or total_background_checks > 0 as is_background_checks_client,

        -- registration
        coalesce(reg_ad.num_registration_submissions, 0) as count_registration_submissions,
        coalesce(
            sum(reg_ad.num_registration_submissions)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_registration_submissions,
        total_registration_submissions > 0 as is_registration_adopted,

        -- secure vault files
        coalesce(svf_ad.num_sv_files, 0) as count_sv_files,
        coalesce(
            sum(svf_ad.num_sv_files) over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc), 0
        )
            as total_sv_files,
        total_sv_files > 0 as is_sv_files_adopted,

        -- client secure vault files
        coalesce(svf_ad.num_client_sv_files, 0) as count_client_sv_files,
        coalesce(
            sum(svf_ad.num_client_sv_files) over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc), 0
        )
            as total_client_sv_files,
        total_client_sv_files > 0 as is_client_sv_files_adopted,

        -- worker secure vault files
        coalesce(svf_ad.num_worker_sv_files, 0) as count_worker_sv_files,
        coalesce(
            sum(svf_ad.num_worker_sv_files) over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc), 0
        )
            as total_worker_sv_files,
        total_worker_sv_files > 0 as is_worker_sv_files_adopted,

        -- custom_documents
        coalesce(cud_ad.num_custom_documents, 0) as count_custom_documents,
        coalesce(
            sum(cud_ad.num_custom_documents)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_custom_documents,
        total_custom_documents > 1 as is_custom_documents_adopted,

        -- termination reasons
        coalesce(ter_ad.num_termination_reasons, 0) as count_termination_reasons,
        coalesce(
            sum(ter_ad.num_termination_reasons)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_termination_reasons,
        total_termination_reasons > 0 as is_termination_reasons_adopted,

        -- termination letters
        coalesce(terl_ad.num_termination_letters, 0) as count_termination_letters,
        coalesce(
            sum(terl_ad.num_termination_letters)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_termination_letters,
        total_termination_letters > 0 as is_termination_letters_adopted,

        -- ndas
        coalesce(nda_dpa.number_ndas, 0) as count_ndas,
        coalesce(
            sum(nda_dpa.number_ndas)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_ndas,
        total_ndas > 0 as is_nda_adopted,

        -- dpas
        coalesce(nda_dpa.number_dpas, 0) as count_dpas,
        coalesce(
            sum(nda_dpa.number_dpas)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_dpas,
        total_dpas > 0 as is_dpa_adopted,

        -- mobility revenue
        coalesce(plat_rev.mobility_revenue_usd, 0) as mobility_revenue_usd,
        coalesce(
            sum(plat_rev.mobility_revenue_usd)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_revenue_usd,

        -- mobility cases
        coalesce(mob_case.number_cases, 0) as count_mobility_cases,
        coalesce(
            sum(mob_case.number_cases) over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc), 0
        )
            as total_mobility_cases,
        coalesce(mob_case.sponsored_cases, 0) as count_mobility_sponsored_cases,
        coalesce(
            sum(mob_case.sponsored_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_sponsored_cases,
        coalesce(mob_case.non_sponsored_cases, 0) as count_mobility_non_sponsored_cases,
        coalesce(
            sum(mob_case.non_sponsored_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_non_sponsored_cases,
        coalesce(mob_case.visa_cases, 0) as count_mobility_visa_cases,
        coalesce(
            sum(mob_case.visa_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_visa_cases,
        coalesce(mob_case.non_visa_cases, 0) as count_mobility_non_visa_cases,
        coalesce(
            sum(mob_case.non_visa_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_non_visa_cases,
        coalesce(mob_case.completed_cases, 0) as count_mobility_completed_cases,
        coalesce(
            sum(mob_case.completed_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_completed_cases,
        coalesce(mob_case.completed_visa_cases, 0) as count_mobility_completed_visa_cases,
        coalesce(
            sum(mob_case.completed_visa_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_completed_visa_cases,
        coalesce(mob_case.completed_non_visa_cases, 0) as count_mobility_completed_non_visa_cases,
        coalesce(
            sum(mob_case.completed_non_visa_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_completed_non_visa_cases,
        coalesce(mob_case.completed_sponsored_cases, 0) as count_mobility_completed_sponsored_cases,
        coalesce(
            sum(mob_case.completed_sponsored_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_completed_sponsored_cases,
        coalesce(mob_case.completed_non_sponsored_cases, 0) as count_mobility_completed_non_sponsored_cases,
        coalesce(
            sum(mob_case.completed_non_sponsored_cases)
                over (partition by active_org_date_spine.organization_id order by active_org_date_spine.date asc),
            0
        )
            as total_mobility_completed_non_sponsored_cases,

        -- mobility adoption
        total_mobility_revenue_usd > 0 or total_mobility_cases > 0 as is_mobility_adopted

    from
        active_org_date_spine
        left join background_checks_created_agg as bgc_ad
            on
                active_org_date_spine.date = bgc_ad.date
                and active_org_date_spine.organization_id = bgc_ad.organization_id
        left join background_checks_adoption as bgc_gd
            on
                active_org_date_spine.date = bgc_gd.date
                and active_org_date_spine.organization_id = bgc_gd.organization_id
        left join registration_submission_agg as reg_ad
            on
                active_org_date_spine.date = reg_ad.date
                and active_org_date_spine.organization_id = reg_ad.organization_id
        left join svf_files_created_agg as svf_ad
            on
                active_org_date_spine.date = svf_ad.date
                and active_org_date_spine.organization_id = svf_ad.organization_id
        left join custom_documents_created_agg as cud_ad
            on
                active_org_date_spine.date = cud_ad.date
                and active_org_date_spine.organization_id = cud_ad.organization_id
        left join termination_reasons_created_agg as ter_ad
            on
                active_org_date_spine.date = ter_ad.date
                and active_org_date_spine.organization_id = ter_ad.organization_id
        left join termination_letters_created_agg as terl_ad
            on
                active_org_date_spine.date = terl_ad.date
                and active_org_date_spine.organization_id = terl_ad.organization_id
        left join onboarding_revenue_agg as plat_rev
            on
                active_org_date_spine.date = plat_rev.date
                and active_org_date_spine.organization_id = plat_rev.organization_id
        left join mobility_cases_created_agg as mob_case
            on
                active_org_date_spine.date = mob_case.date
                and active_org_date_spine.organization_id = mob_case.organization_id
        left join active_contracts_with_bgc_agg as bgc_contracts
            on
                active_org_date_spine.date = bgc_contracts.date
                and active_org_date_spine.organization_id = bgc_contracts.organization_id
        left join nda_dpa_organizations as nda_dpa
            on
                active_org_date_spine.date = nda_dpa.date
                and active_org_date_spine.organization_id = nda_dpa.organization_id

)

select *
from final
