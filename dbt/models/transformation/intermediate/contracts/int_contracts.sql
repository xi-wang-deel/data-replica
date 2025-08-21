-- int_contracts

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with contracts as (

    select
        -- IDs
        c.contract_id,
        c.contract_oid,
        null as eor_contract_id,
        null as eor_employee_contract_id,
        null as eor_employee_contract_oid,
        null as eor_id,
        c.contract_id as employee_contract_id, -- Temporary field for joining
        c.client_legal_entity_id,
        c.client_profile_id,
        c.contractor_profile_id,
        c.creator_profile_id,
        c.eor_team_id,
        c.hris_profile_id,
        c.team_id,
        c.template_id,
        c.job_title_id,
        c.seniority_id,
        c.custom_template_id,
        c.signature_request_id,

        -- Strings
        c.admin_dash_link,
        null as eor_employee_contract_admin_dash_link,
        c.status,
        c.name,
        c.state,
        c.job_title_name,
        c.contract_type,
        c.contract_type_group,
        c.contract_type_main,
        c.first_sign,
        c.currency,
        c.country,
        c.timezone,
        c.invited_client_email,
        c.note,
        c.who_reports,
        c.invited_contractor_email,
        c.description,
        c.special_clause,
        c.client_signature,
        null as eor_signature_on_ea,
        c.pdf,
        c.attachment,
        c.contractor_signature,
        c.client_signed_at,
        c.contractor_signed_at,
        null as eor_signature_on_sow,
        c.national_register_number,
        c.termination_notice_days_group,
        c.days_to_start,

        -- Numbers
        c.termination_notice_days,
        c.withholding_tax_percentage,
        c.time_to_countersign,
        null as time_to_countersign_eor_ea,
        c.days_to_start_bucket,

        -- Booleans
        c.is_contractor_invited,
        c.may_have_equity,
        c.is_main_income,
        c.country_specific_check_items_done,
        c.has_required_docs,
        c.is_paid_outside_of_deel,

        -- Dates
        c.completed_at,
        c.completion_date,
        c.effective_date,
        c.initial_effective_date,
        c.signed_completion_date,

        -- Timestamps
        null as eor_signed_sow_at,
        null as eor_signed_ea_at,
        c.additional_information_reviewed_at,
        c.created_at,
        c.updated_at

    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_eor_contract_mapping') }} as eor
            on c.contract_id = eor.contract_id
    where eor.contract_id is null

    union all

    select

        -- IDs
        contract_id,
        contract_oid,
        eor_contract_id,
        eor_employee_contract_id,
        eor_employee_contract_oid,
        eor_id,
        eor_employee_contract_id as employee_contract_id, -- Temporary field for joining
        client_legal_entity_id,
        client_profile_id,
        contractor_profile_id,
        creator_profile_id,
        eor_team_id,
        hris_profile_id,
        team_id,
        template_id,
        job_title_id,
        seniority_id,
        custom_template_id,
        null as signature_request_id,

        -- Strings
        admin_dash_link,
        eor_employee_contract_admin_dash_link,
        status,
        name,
        state,
        job_title_name,
        contract_type,
        contract_type_group,
        contract_type_main,
        first_sign,
        currency,
        country,
        timezone,
        invited_client_email,
        note,
        who_reports,
        invited_contractor_email,
        description,
        special_clause,
        client_signature,
        eor_signature_on_ea,
        pdf,
        attachment,
        contractor_signature,
        client_signed_at,
        contractor_signed_at,
        eor_signature_on_sow,
        national_register_number,
        termination_notice_days_group,
        days_to_start,

        -- Numbers
        termination_notice_days,
        withholding_tax_percentage,
        time_to_countersign,
        time_to_countersign_eor_ea,
        days_to_start_bucket,

        -- Booleans
        is_contractor_invited,
        may_have_equity,
        is_main_income,
        country_specific_check_items_done,
        has_required_docs,
        is_paid_outside_of_deel,

        -- Dates
        completed_at,
        completion_date,
        effective_date,
        initial_effective_date,
        signed_completion_date,

        -- Timestamps
        eor_signed_sow_at,
        eor_signed_ea_at,
        additional_information_reviewed_at,
        created_at,
        updated_at

    from {{ ref('int_eor_contract_mapping') }}

),

business_unit_contract_mapping as (
    select distinct
        contract_type,
        business_unit,
        primary_product_code
    from {{ ref('business_unit_contract_mapping') }}
),

tags as (
    select
        entity_tags.contract_id,
        array_agg(public_tags.name) as current_tags
    from {{ ref('stg_deel_public__entity_tags') }} as entity_tags
        left join {{ ref('stg_deel_public__tags') }} as public_tags on entity_tags.tag_id = public_tags.id
    where entity_tags.contract_id is not null
    group by 1
),

payg_work_submitted as (
    select distinct contract_id
    from
        {{ ref('int_hourly_report') }}
    where
        date_trunc(month, reported_at) >= date_trunc(month, current_date)
        and status not in ('new', 'not_payable', 'declined')
        and type not in ('deduction', 'time_off')
),

int_mobility_contract_documents as (
    select
        contract_oid,
        case_type_id,
        document_type_id,
        sponsored_by = 'deel' as is_visa_sponsored_by_deel
    from {{ ref('int_mobility_contract_documents') }}
    -- fetching the latest document for each contract
    qualify row_number() over (partition by contract_oid order by document_created_at desc) = 1
),

has_benefit_flag as (
    select distinct contract_id
    from {{ ref('stg_deel_benefits__contract_benefits') }}
    where
        status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED', 'NOT_ENROLLED')
        and coalesce(effective_to, '2100-01-01') > current_date
),

was_mass_upload_contract_flag as (
    select distinct contract_id
    from {{ ref('stg_deel_public__spreadsheet_import_rows') }}
),

has_background_check as (
    select distinct contract_oid
    from {{ ref('stg_deel_verifications__background_checks') }}
),

salesforce_owner as (
    select
        account_owner_id,
        try_to_numeric(organization_id) as organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
    qualify row_number() over (partition by try_to_numeric(organization_id) order by account_created_at desc) = 1
),

cdd1_screenings as (
    select
        organization_id,
        status as cdd1_status,
        created_at as cdd1_created_at,
        updated_at as cdd1_updated_at,
        row_number() over (partition by organization_id order by created_at asc) as cdd1_screening_number_per_organization,
        case when cdd1_screening_number_per_organization > 1 then date_trunc(day, created_at)::date end as cdd1_date_of_screening
    from {{ ref('stg_deel_public__cdd1_screenings') }}
),

cdd2_screenings as (
    select
        organization_id,
        status as cdd2_status,
        created_at as cdd2_created_at,
        updated_at as cdd2_updated_at
    from {{ ref('stg_deel_public__cdd2_screenings') }}
    where is_active
),

last_status_change as (
    select
        contract_id,
        max(status_updated_at) as last_status_updated_at
    from {{ ref('int_contract_statuses_history') }}
    group by 1
),

start_date_buffer as (
    select
        country_code,
        start_date_buffer
    from {{ ref('int_eor_country_data') }}
    where start_date_buffer is not null
    qualify row_number() over (partition by country_code order by start_date_buffer desc) = 1
),

contracts_w_misclassification_signal as (
    select
        contract_id,
        max(created_at) as latest_misclassification_signal_created_at
    from {{ ref('stg_deel_public__misclassification_signals') }}
    group by 1
),

contract_addons as (
    select
        contract_id,
        product_type,
        is_active
    from {{ ref('int_contract_addon_activation_dates') }}
    qualify row_number() over (partition by contract_id order by activated_at desc) = 1
),

last_contract_per_worker as (
    select
        c.contract_id,
        iff(row_number() over (partition by wp.profile_id order by c.created_at desc) = 1, true, false) as is_latest_contract_for_worker
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_worker_profile_to_contract_mapping') }} as wp
            on c.contract_id = wp.contract_id
),

contract_revenues as (
    select
        truncate(contract_id) as contract_id,
        count(distinct date_trunc(month, revenue_date)) as unique_months_generating_revenue,
        sum(revenue_in_usd) as total_revenue,
        total_revenue / nullif(unique_months_generating_revenue, 0) as avg_monthly_revenue,
        min(case when revenue_in_usd > 0 then revenue_date end) as first_revenue_date,
        count(
            distinct
            iff(
                new_revenue_type = 'SaaS Subscription'
                and revenue_date
                between date_trunc(month, current_date) - interval '6 month'
                and date_trunc(month, current_date) - interval '1 day',
                date_trunc(month, revenue_date),
                null
            )
        ) as unique_months_generating_saas_revenue_last_6_months,
        sum(
            iff(
                new_revenue_type = 'SaaS Subscription'
                and revenue_date
                between date_trunc(month, current_date) - interval '6 month'
                and date_trunc(month, current_date) - interval '1 day',
                revenue_in_usd,
                0
            )
        ) as total_saas_revenue_last_6_months,
        div0(
            total_saas_revenue_last_6_months,
            unique_months_generating_saas_revenue_last_6_months
        ) as avg_monthly_saas_revenue_last_6_months
    from {{ ref('fact_revenues_base') }} -- Actually an intermediate model; Name is misleading
    group by 1
),

embedded_contracts as (
    select
        payroll_legal_entity_id,
        has_embedded_payroll_enabled
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where
        is_latest_payroll_setting = true
        and experience_type = 'GP'
),

mobility_flags as (
    select
        contract_id,
        boolor_agg(mobility_management_fee_usd > '0') as eor_has_mobility_management_fee_revenue
    from {{ ref('int_eor_revenues') }}
    group by 1
),

int_contract_payment_aggregates as (
    select
        contract_id,
        new_or_renewal_payment,
        first_payment_at,
        last_payment_at,
        next_payment_due_at,
        latest_hourly_report_type,
        latest_hourly_report_status,
        latest_hourly_report_reported_at,
        paid_work_last_complete_month_amount_usd,
        payment_cycle_status,
        is_parent_invoice
    from {{ ref('int_contract_payment_aggregates') }}
    qualify row_number() over (partition by contract_id order by cycle_start_date desc) = 1
),

contract_field_skip_reasons as (
    select
        c.contract_id,
        array_agg(distinct flattened_json.key::string) as contract_fields_skip_reasons
    from {{ ref('stg_deel_public__contract') }} as c,
        lateral flatten(input => c.data:additionalInfo) as flattened_json
    where flattened_json.value:skipReason is not null
    group by 1
),

contracts_through_api as (
    select
        contract_oid,
        boolor_agg(is_contract_created) as is_contract_created_via_api
    from {{ ref('int_api_logs_unioned') }}
    group by 1
),

draft_contracts as (
    select dc.contract_id
    from {{ ref('stg_deel_public__draft_contracts') }} as dc
    where dc.contract_id is not null
    group by 1
),

abandoned_contracts as (
    select ac.contract_id
    from {{ ref('stg_deel_public__abandoned_contracts') }} as ac
    group by 1
),

multirate_contracts as (
    select
        contract_id,
        iff(count(deactivated_at) = 0 or max(activated_at) > max(deactivated_at), true, false) as ic_is_multirate_active
    from {{ ref('int_multirate_contract_activation') }}
    group by 1
),

approval_framework as (
    select
        contract_id,
        boolor_agg(approval_request_id is not null) as ic_is_used_in_line_item_approval_framework
    from {{ ref('int_hourly_report') }}
    group by all

),

worker_names as (
    select
        contracts.contract_id,
        lower(coalesce(worker_profiles.first_name, peo_contracts.first_name, hris_profiles.first_name)) as worker_first_name,
        lower(coalesce(worker_profiles.last_name, peo_contracts.last_name, hris_profiles.last_name)) as worker_last_name,
        coalesce(hris_profiles.date_of_birth, worker_profiles.birth_date) as worker_date_of_birth
    from contracts as contracts
        left join {{ ref('stg_deel_peo__peo_contracts') }} as peo_contracts
            on contracts.contract_id = peo_contracts.deel_contract_id
        left join {{ ref('int_worker_profile_to_contract_mapping') }} as worker_profiles
            on contracts.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hris_profiles
            on contracts.hris_profile_id = hris_profiles.hris_profile_id
),

-- Identify the person across multiple organizations
person_identification as (
    select
        contract_id,
        {{ dbt_utils.generate_surrogate_key(['worker_first_name', 'worker_last_name', 'worker_date_of_birth']) }} as worker_name_birthdate_id
    from worker_names
    where
        -- filter out people that don't have the info necessary for id generation
        worker_first_name is not null
        and worker_last_name is not null
        and worker_date_of_birth is not null
        and worker_first_name != 'Auto' -- these are some kind of auto generated test contracts made in 2021
),

-- Contracts created via Deel Talent
deel_talent_candidates as (
    select
        candidates.email,
        candidates.created_at,
        requisitions.organization_id
    from {{ ref('stg_deel_vms__candidates') }} as candidates
        left join {{ ref('stg_deel_vms__vendor_requisitions') }} as vendor_requisitions
            on candidates.vendor_requisition_id = vendor_requisitions.vendor_requisition_id
        left join {{ ref('stg_deel_vms__requisitions') }} as requisitions
            on vendor_requisitions.requisition_id = requisitions.requisition_id
    qualify row_number() over (partition by candidates.email order by candidates.created_at desc) = 1
),

health_insurance_enrollments as (
    select
        contract_id,
        start_date,
        status,
        cancelled_at
    from {{ ref('stg_deel_public__health_insurance_enrollments') }}
    qualify row_number() over (partition by contract_id order by updated_at desc) = 1 -- there were duplicate entries for the contract 1972383
),

abandoned_ic_contract as (
    select
        contract_id,
        max(paid_at) as latest_paid_at
    from {{ ref('int_child_invoices') }}
    where
        contract_type_main = 'ic'
        and status = 'paid'
        and is_paid_to_contractor = true -- we use this flag to check if funds were released to contractor, sometimes invoice might be marked as paid, but actually we haven't got money from client
        and type = 'PAYMENT' -- to exclude shield deposits
    group by all
),

base_invoices as (
    {{ dbt_utils.union_relations([ ref('int_child_invoices'),ref('int_payment_statements') ]) }} --noqa
),

invoice_atts as (
    select
        organization_id,
        min(
            iff(is_paid = true and type = 'PAYMENT', paid_at, null)
        )::date as org_first_payment_date
    from base_invoices
    group by 1
),

product_admin_tags as (
    select
        organization_id,
        boolor_agg(tag_id = 499) as has_reseller_tag,
        boolor_agg(tag_id in ({{ paygroup_tag_ids() }})) as has_paygroup_tag
    from {{ ref('product_admin_tags') }}
    group by 1
),

client_submitted_equity_tax_events as (
    select
        contract_id,
        count(distinct equity_tax_event_id) as count_equity_tax_events_by_client
    from {{ ref('stg_deel_public__equity_tax_events') }}
    where verification_status = 'SENT_FOR_PROCESSING'
    group by all
),

admin_submitted_equity_tax_events as (
    select
        ege.contract_id,
        count(distinct ege.equity_grant_event_id) as count_equity_tax_events_by_deel_admin
    from {{ ref('stg_deel_public__equity_grant_events') }} as ege
        inner join {{ ref('stg_deel_public__equity_payroll_cycles') }} as epc
            on ege.equity_payroll_cycle_id = epc.equity_payroll_cycle_id
    where
        ege.equity_grant_event_id not in (
            select ete.equity_grant_event_id
            from {{ ref('stg_deel_public__equity_tax_events') }} as ete
            where ete.verification_status = 'SENT_FOR_PROCESSING'
        )
    group by all
),

benefits_flags as (
    select
        contract_id,
        boolor_agg(
            coalesce(client_selected_provider_id, employee_selected_provider_id) is not null
            and coalesce(benefit_type, employee_selected_benefit_type) = 'HEALTHCARE'
        ) as is_healthcare_benefit_offered,
        boolor_agg(
            coalesce(client_selected_provider_id, employee_selected_provider_id) is not null
            and coalesce(benefit_type, employee_selected_benefit_type) = 'LIFE_INSURANCE'
        ) as is_life_benefit_offered,
        boolor_agg(
            coalesce(client_selected_provider_id, employee_selected_provider_id) is not null
            and coalesce(benefit_type, employee_selected_benefit_type) = 'PENSION'
        ) as is_pension_benefit_offered,
        boolor_agg(
            coalesce(client_selected_provider_id, employee_selected_provider_id) is not null
            and coalesce(benefit_type, employee_selected_benefit_type) = 'MEAL_VOUCHER'
        ) as is_meal_voucher_offered,
        boolor_agg(
            coalesce(client_selected_provider_id, employee_selected_provider_id) is not null
            and coalesce(benefit_type, employee_selected_benefit_type) = 'FERTILITY'
        ) as is_fertility_benefit_offered,
        boolor_agg(
            coalesce(client_selected_provider_id, employee_selected_provider_id) is not null
            and coalesce(benefit_type, employee_selected_benefit_type) = 'MENTAL_HEALTH'
        ) as is_mental_health_benefit_offered,
        boolor_agg(
            status = 'ENROLLED' and coalesce(benefit_type, employee_selected_benefit_type) = 'HEALTHCARE'
        ) as is_enrolled_to_healthcare_benefit,
        boolor_agg(
            status = 'ENROLLED' and coalesce(benefit_type, employee_selected_benefit_type) = 'LIFE_INSURANCE'
        ) as is_enrolled_to_life_benefit,
        boolor_agg(
            status = 'ENROLLED' and coalesce(benefit_type, employee_selected_benefit_type) = 'PENSION'
        ) as is_enrolled_to_pension_benefit,
        boolor_agg(
            status = 'ENROLLED' and coalesce(benefit_type, employee_selected_benefit_type) = 'MEAL_VOUCHER'
        ) as is_enrolled_to_meal_voucher_benefit,
        boolor_agg(
            status = 'ENROLLED' and coalesce(benefit_type, employee_selected_benefit_type) = 'FERTILITY'
        ) as is_enrolled_to_fertility_benefit,
        boolor_agg(
            status = 'ENROLLED' and coalesce(benefit_type, employee_selected_benefit_type) = 'MENTAL_HEALTH'
        ) as is_enrolled_to_mental_health_benefit,
        boolor_agg(
            is_benefit_mandatory = true and coalesce(benefit_type, employee_selected_benefit_type) = 'HEALTHCARE'
        ) as is_healthcare_benefit_mandatory,
        boolor_agg(
            is_benefit_mandatory = true and coalesce(benefit_type, employee_selected_benefit_type) = 'LIFE_INSURANCE'
        ) as is_life_benefit_mandatory,
        boolor_agg(
            is_benefit_mandatory = true and coalesce(benefit_type, employee_selected_benefit_type) = 'PENSION'
        ) as is_pension_benefit_mandatory,
        boolor_agg(
            is_benefit_mandatory = true and coalesce(benefit_type, employee_selected_benefit_type) = 'MEAL_VOUCHER'
        ) as is_meal_voucher_benefit_mandatory,
        boolor_agg(
            is_benefit_mandatory = true and coalesce(benefit_type, employee_selected_benefit_type) = 'FERTILITY'
        ) as is_fertility_benefit_mandatory,
        boolor_agg(
            is_benefit_mandatory = true and coalesce(benefit_type, employee_selected_benefit_type) = 'MENTAL_HEALTH'
        ) as is_mental_health_benefit_mandatory,
        boolor_agg(
            is_ben_admin = true
        ) as is_ben_admin
    from {{ ref('int_ba_benefits') }}
    group by 1
),

final as (
    select
        -- Grouping is made according to context except IDs.
        -- Please follow this grouping when adding fields.
        -- IDs
        contracts.contract_id,
        contracts.contract_oid,
        contracts.eor_contract_id,
        contracts.eor_employee_contract_id,
        contracts.eor_employee_contract_oid,
        contracts.eor_id,
        contracts.hris_profile_id,
        hris_profiles.hris_profile_oid,
        contracts.creator_profile_id,
        case
            when contracts.contract_type_main = 'eor' then coalesce(worker_profiles.profile_id, eor_contracts.employee_profile_id)
            else coalesce(worker_profiles.profile_id, eor_contracts.employee_profile_id, contracts.contractor_profile_id)
        end as worker_profile_id,
        worker_profiles.user_id as worker_user_id,
        worker_country.country_id as worker_country_id, -- TODO: rename to worker_residential_country_id
        client_profiles.profile_id as client_profile_id,
        client_profiles.legal_client_profile_id,
        client_profiles.user_id as client_user_id,
        client_country.country_id as client_country_id,  -- TODO: remove, it is redundant with client_legal_entity_id
        coalesce(ccm.client_legal_entity_id, contracts.client_legal_entity_id) as client_legal_entity_id,  --use the old source if missing in ccm model
        ccm.contract_owning_legal_entity_id,
        coalesce(base_team.organization_id, employee_org.organization_id) as organization_id,
        org_country.country_id as org_country_id,
        coalesce(contracts.team_id, employee_org.team_id) as team_id,
        contracts.eor_team_id,
        contracts.job_title_id,
        contracts.seniority_id,
        contracts.template_id,
        contracts.custom_template_id,
        ct.termination_id,
        ct.termination_reason_id,
        ct.termination_impact_id,
        iae.account_id,
        sf_owner.account_owner_id,
        msa.msa_unique_key,
        msa.msa_contract_id,
        shield_aggreements.msa_contract_id as shield_msa_contract_id,  -- To Do: Deprecate shield_msa_contract_id. Keeping it for now in case it is still used.
        msa.msa_document_id,
        case
            when contracts.contract_type_main = 'eor' then eors.legal_entity_id
            when contracts.contract_type_main = 'gp' then contracts.client_legal_entity_id
        end as payroll_legal_entity_id, -- TO DO: check payroll entity for other contract types
        contracts.signature_request_id,
        pi.worker_name_birthdate_id,

        -- Employment Country Data
        ccm.contract_country as employment_country, -- TODO: remove as it is redundant with contract_country
        ccm.contract_state as employment_state_final, -- TODO: remove as it is redundant with contract_state
        employment_country.name as employment_country_full_name, -- TODO: rename to contract_country_[]
        employment_country.common_name as employment_country_common_name, -- TODO: rename to contract_country_[]
        employment_country.official_name as employment_country_official_name, -- TODO: rename to contract_country_[]
        employment_country.deel_region as employment_country_deel_region, -- TODO: rename to contract_country_[]
        employment_country.sub_region as employment_country_sub_region, -- TODO: rename to contract_country_[]

        -- Contract Core Info
        -- This group collects info mainly from the source contract table and for mainly fields that are common to all contract types.
        -- These fields are related to the contract itself
        contracts.contract_type,
        contracts.contract_type_group,
        contracts.contract_type_main,
        contracts.status,
        coalesce(dc.contract_id is not null, false) as is_currently_draft,
        coalesce(ac.contract_id is not null, false) as is_abandoned_contract,
        last_stat_change.last_status_updated_at,
        milestones.is_active_now, -- this includes internal eors as well
        contracts.admin_dash_link,
        contracts.name,
        contracts.job_title_name,
        seniority.seniority_name,
        seniority.seniority_level,
        case
            when
                contracts.contract_type_main = 'gp'
                and embedded.payroll_legal_entity_id is not null
                and embedded.has_embedded_payroll_enabled = true then 'us_services'
            else coalesce(bucm.business_unit, 'no_business_unit_attributed')
        end as business_unit,
        case
            when bucm.primary_product_code is null then 'no_primary_product_attributed'
            when contracts.contract_type_main = 'ic' and shield_contracts.contract_id is not null then 'cor'
            when
                contracts.contract_type_main = 'gp'
                and embedded.payroll_legal_entity_id is not null
                and embedded.has_embedded_payroll_enabled = true then 'usp'
            else bucm.primary_product_code
        end as primary_product_code,
        case
            when contracts.contract_type_main = 'eor' then employment_state_final -- TODO: remove as this is precomputed in ccm
            when contracts.contract_type_main is not null then ccm.contract_state
            else contracts.state
        end as contract_state,
        iff(contracts.contract_type_main is not null, ccm.contract_country, contracts.country) as contract_country,
        ccm.client_legal_entity_country,
        ccm.contract_owning_legal_entity_country,
        contracts.timezone,
        contracts.who_reports,
        contracts.note,
        contracts.description,
        contracts.pdf,
        --         array_cat(
        --             coalesce(tags.current_tags, []),
        --             coalesce(emp_tags.current_tags, [])
        --         ) as current_tags,
        tags.current_tags,
        hpd.hiring_status as people_list_status,
        ho.hiring_objective,
        ho.hiring_objective_details,
        i9_sections_1.status as i9_sections_1_status,
        i9_sections_2.status as i9_sections_2_status,
        contracts.national_register_number, -- Missing IC and EOR values. Looker usage is always EOR (so it's always null). Also, should we remove this because it's PII?
        was_mass_upload.contract_id is not null as was_in_mass_upload,
        contracts.has_required_docs,
        lcpw.is_latest_contract_for_worker,
        iff(contracts.contract_type_main = 'gp' and embedded.payroll_legal_entity_id is not null, embedded.has_embedded_payroll_enabled, false)
            as is_usp_embedded_contract,
        sr.contract_fields_skip_reasons,
        api.is_contract_created_via_api,
        iff(ctr_old.old_contract_oid is not null, true, false) as is_initiating_contract_of_transition_flow,
        iff(ctr_new.new_contract_oid is not null, true, false) as is_created_through_contract_transition_flow,
        coalesce(deel_talent_candidates.email is not null, false) as is_contract_created_via_deel_talent,
        coalesce(fake.is_manually_reviewed_fake_contract or fake.is_probable_fake_contract, false) as is_likely_fake_contract,
        iff(coalesce(base_team.organization_id, employee_org.organization_id) = 3536, true, false) as is_deel_internal_worker,
        rank() over (partition by pi.worker_name_birthdate_id order by milestones.activated_at asc) as rank_of_contract,

        -- Contract Main Milestones
        -- This group is for main milestone points of a contract within its whole lifecycle.
        coalesce(milestones.created_at, contracts.created_at) as created_at,
        case
            when datediff('day', coalesce(milestones.created_at, contracts.created_at), current_date()) > 30 then ' 30 days +'
            else to_char(coalesce(milestones.created_at, contracts.created_at), 'yyyy-mm-dd')
        end as created_date_category,
        contracts.first_sign,
        contracts.time_to_countersign,
        milestones.activated_at,
        milestones.deactivated_at,
        milestones.first_work_date as start_date, -- To-Do: Change final naming to first_work_date
        contracts.effective_date,
        contracts.days_to_start as days_to_effective,
        contracts.days_to_start_bucket as days_to_effective_bucket,
        coalesce(milestones.expected_end_date, contracts.completion_date) as expected_end_date,
        coalesce(milestones.actual_end_date, contracts.completed_at) as actual_end_date,
        coalesce(milestones.end_date, contracts.completed_at, contracts.completion_date) as end_date,
        milestones.invitation_date,
        milestones.sign_up_date,
        milestones.additional_docs_submitted_date,
        milestones.compliance_docs_submitted_date,
        milestones.bank_details_completed_date,
        greatest_ignore_nulls(contracts.updated_at, eor_contracts.updated_at, peo_contracts.updated_at) as updated_at,

        -- Contract IC specific info
        -- Fields related to the contract itself and specific to IC contracts
        iff(contracts.contract_type_main = 'ic', contracts.is_main_income, null) as ic_is_main_income,
        contracts.special_clause as ic_special_clause,
        contracts.attachment as ic_attachment,
        contracts.withholding_tax_percentage as ic_withholding_tax_percentage,
        iff(contracts.contract_type_main = 'ic', required_contracts.contract_id is not null, null) as ic_is_w9_tax_form_required,
        iff(contracts.contract_type_main = 'ic', required_contracts.has_w9_tax_form_uploaded, null) as ic_has_w9_tax_form_uploaded,
        iff(ms.contract_id is not null, true, false) as ic_has_misclassification_signal,
        ms.latest_misclassification_signal_created_at as ic_latest_misclassification_signal_created_at,
        iff(contracts.contract_type_main = 'ic', contracts.is_paid_outside_of_deel, null) as ic_is_paid_outside_of_deel,
        iff(
            contracts.contract_type_main = 'ic', current_date > dateadd(month, 4, coalesce(abandoned_ic_contract.latest_paid_at, '2000-01-01')), false
        )
            as is_abandoned_ic_contract,
        case
            when
                contracts.contract_type_main = 'ic' and addons.is_active and addons.product_type = 'premium' and addons.contract_id is not null
                then true
            when contracts.contract_type_main = 'ic' and addons.contract_id is null then false
            when contracts.contract_type_main != 'ic' and addons.contract_id is null then null
        end as ic_is_premium_active,
        case
            when milestones.is_active_now and contracts.contract_type_main = 'ic' and shield_contracts.contract_id is not null then false
            when milestones.is_active_now and contracts.contract_type_main = 'ic' and ic_is_premium_active then false
            when milestones.is_active_now and contracts.contract_type_main = 'ic' then true
            else false
        end as is_contract_misclassification_assesment_eligible,
        mrc.ic_is_multirate_active,
        iff(contracts.contract_type_main = 'ic', approval_framework.ic_is_used_in_line_item_approval_framework, null)
            as ic_is_used_in_line_item_approval_framework,
        shield_contracts.client_signed_at as shield_sow_client_signed_at,
        iff(contracts.contract_type_main = 'ic', cormta.contract_id is not null, null) as shield_has_early_termination_mta,

        -- Contract EOR specific info
        -- Fields related to the contract itself and specific to EOR contracts
        contracts.eor_employee_contract_admin_dash_link,
        iff(contracts.contract_type in ('eor', 'employee'), contracts.country_specific_check_items_done, null)
            as eor_country_specific_check_items_done,
        contracts.eor_signature_on_sow,
        eor_contracts.has_work_visa as eor_has_work_visa,
        start_date_buffer.start_date_buffer as eor_start_date_buffer,
        contracts.time_to_countersign_eor_ea,
        contracts.eor_signed_sow_at,
        contracts.eor_signed_ea_at,
        eor_pay_dates.eor_expected_pay_date,
        contracts.additional_information_reviewed_at as eor_employee_additional_information_reviewed_at,
        eor_sow.probation_period as eor_probation_period,

        -- Contract Addons/Features
        -- Fields related addons or features that are in contract level and can be added to contract
        shield_contracts.contract_id is not null as is_shielded,
        has_background_check.contract_oid is not null as has_background_check,
        has_benefit_flag.contract_id is not null as has_benefits,
        coalesce(sub.contract_oid is not null, false) as has_mobility_management_fee_subscription,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'nda', true, false)) as has_nda_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'dpa', true, false)) as has_dpa_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'hofy', true, false)) as has_hofy_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'provided_equipment', true, false))
            as has_provided_equipment_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'travel_insurance', true, false))
            as has_travel_insurance_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'coworking_accesses', true, false))
            as has_coworking_accesses_active,
        iff(contracts.contract_type_main = 'ic', hie.start_date <= current_date and hie.status != 'INVITED' and hie.cancelled_at is null, null) as ic_has_health_insurance, ----enrollment can be at a future date

        -- Employment Terms
        -- Fields related to compensation data of the contract.
        coalesce(et.compensation_currency, contracts.currency) as compensation_currency, ----coalesce for missing contracts in employment_terms
        et.compensation_scale,
        case
            when coalesce(base_team.organization_id, employee_org.organization_id) = '3536' then null
            else et.compensation_rate
        end as compensation_rate,
        case
            when coalesce(base_team.organization_id, employee_org.organization_id) = '3536' then null
            else et.compensation_rate_usd
        end as compensation_rate_usd,
        case
            when coalesce(base_team.organization_id, employee_org.organization_id) = '3536' then null
            else et.annualized_compensation_estimated
        end as annualized_compensation_estimated,
        case
            when coalesce(base_team.organization_id, employee_org.organization_id) = '3536' then null
            else et.annualized_compensation_estimated_usd
        end as annualized_compensation_estimated_usd,
        case
            when coalesce(base_team.organization_id, employee_org.organization_id) = '3536' then null
            else et.annualized_earnings
        end as annualized_earnings,
        case
            when coalesce(base_team.organization_id, employee_org.organization_id) = '3536' then null
            else et.annualized_earnings_usd
        end as annualized_earnings_usd,
        coalesce(et.is_hourly_compensation, false) as is_hourly_compensation,
        coalesce(et.job_title, trim(eor_sow.job_title), contracts.job_title_name) as job_title,
        et.job_title_clean, -- Double check: What do do here?
        et.seniority_level_clean,
        et.job_title_clean_grouped, -- field used by AI team
        case -- For EOR contracts, use modified logic that was pre-existing in int_eor_contracts.
            when contracts.contract_type_main = 'eor'
                then
                    greatest_ignore_nulls(
                        milestones.first_work_date, convert_timezone(
                            contracts.timezone,
                            coalesce(et.employment_term_effective_date, eor_sow.effective_date)
                        )
                    )
            else et.employment_term_effective_date
        end as compensation_effective_date,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have.
        coalesce(et.payment_cycle_scale, work_statments.cycle_scale) as payment_cycle_scale, --coalesce for missing contracts in employment_terms
        contract_payments.payment_cycle_status,
        contract_payments.paid_work_last_complete_month_amount_usd,
        ws_pending.contract_id is not null as has_pending_ws,
        iff(contracts.contract_type_group in ('payg'), payg_work_submitted.contract_id is not null, null) as has_work_submitted_payg,
        contract_payments.new_or_renewal_payment,
        contract_payments.first_payment_at,
        contract_payments.last_payment_at,
        contract_payments.next_payment_due_at,
        contract_payments.latest_hourly_report_type,
        contract_payments.latest_hourly_report_status,
        contract_payments.latest_hourly_report_reported_at,
        -- Salary Insights Fields
        -- Fields related to evaluating the performance of Salary Insights
        salary_insights.is_salary_insight_match,
        salary_insights.salary_insight_evaluation_score,
        salary_insights.confidence,

        -- Worker Fields
        -- Fields related to the information about the worker profile of the contract.
        worker_profiles.worker_profile_type,
        coalesce(worker_profiles.name, eor_sow.employee_legal_name) as worker_name,
        coalesce(worker_profiles.first_name, peo_contracts.first_name, hris_profiles.first_name) as worker_first_name,
        worker_profiles.middle_name as worker_middle_name,
        coalesce(worker_profiles.last_name, peo_contracts.last_name, hris_profiles.last_name) as worker_last_name,
        coalesce(worker_profiles.email, eor_sow.employee_email) as worker_email,
        worker_country.alpha_2 as worker_country, -- TODO: remove as it is redundant with worker_residential_country
        worker_country.name as worker_country_full_name, -- TODO: rename to worker_residential_country_full_name
        worker_country.common_name as worker_country_common_name, -- TODO: rename to worker_residential_country_common_name
        worker_country.official_name as worker_country_official_name, -- TODO: rename to worker_residential_country_official_name
        worker_country.deel_region as worker_country_deel_region, -- TODO: rename to worker_residential_country_deel_region
        worker_country.sub_region as worker_country_sub_region, -- TODO: rename to worker_residential_country_sub_region
        ccm.worker_citizen_country,
        ccm.worker_residential_country,
        ccm.worker_tax_residence_country,
        worker_profiles.legal_company_name as worker_legal_company_name,
        worker_profiles.company_country as worker_company_country, -- TODO: remove
        worker_profiles.domain as worker_domain,
        worker_profiles.job_title as worker_job_title,
        worker_profiles.kyc as worker_kyc,
        coalesce(inv.invited_worker_email, contracts.invited_contractor_email) is not null as is_worker_invited,
        case
            when lower(peo_contracts.work_location_code) ilike '%wfh%' or lower(peo_contracts.work_location_code) ilike '%remote%' then true
            when lower(eor_contracts.work_arrangement) ilike '%remote%' then true
            when ccm.worker_residential_country != ccm.contract_owning_legal_entity_country then true
        end as is_working_remotely,
        coalesce(inv.invited_worker_email, contracts.invited_contractor_email) as invited_worker_email,
        contracts.contractor_signature as worker_signature,
        coalesce(milestones.worker_signed_at, contracts.contractor_signed_at) as worker_signed_at,
        worker_profiles.created_at as worker_created_at,
        worker_profiles.email_onboarded_at as worker_email_onboarded_at,
        worker_profiles.last_login as worker_last_login_at,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        client_profiles.profile_type as client_profile_type,
        coalesce(client_profiles.name, peo_clients.client_name) as client_name,
        client_profiles.email as client_email,
        client_country.alpha_2 as client_country, -- TODO: remove as it is redundant with client_legal_entity_country
        client_country.name as client_country_full_name, -- TODO: rename to client_legal_entity_country_full_name
        client_country.deel_region as client_deel_region, -- TODO: rename to client_legal_entity_deel_region
        client_country.sub_region as client_sub_region, -- TODO: rename to client_legal_entity_sub_region
        client_profiles.legal_company_name as client_legal_company_name,
        client_profiles.company_country as client_company_country, -- TODO: remove
        client_profiles.domain as client_domain,
        client_profiles.job_title as client_job_title,
        client_profiles.kyc as client_kyc,
        contracts.client_signature,
        contracts.eor_signature_on_ea,
        coalesce(milestones.client_signed_at, contracts.client_signed_at) as client_signed_at,
        inv.client_invited_at as ic_client_invited_at,
        coalesce(inv.invited_client_email, contracts.invited_client_email) as invited_client_email,
        client_profiles.created_at as client_created_at,
        client_profiles.email_onboarded_at as client_email_onboarded_at,
        client_profiles.last_login as client_last_login_at,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        org.name as company_name,
        org.legal_company_name_clean,
        iae.company_size_segment,
        iae.segment_enriched as company_segment,
        iae.industry_enriched as industry,
        iae.hq_country_iso_2_enriched as organization_hq_country_code,
        org_country.alpha_2 as organization_country_code,
        org_country.name as org_country_full_name,
        org_country.common_name as org_country_common_name,
        org_country.official_name as org_country_official_name,
        org_country.deel_region as org_country_deel_region,
        org_country.sub_region as org_country_sub_region,
        iatts.org_first_payment_date,
        product_admin_tags.has_paygroup_tag,
        org.deel_hr_access_status_changed_at,
        datediff('day', le.created_at, contracts.created_at) as time_from_client_entity_to_contract_creation_days,

        -- Salesforce Fields
        -- Fields that are coming from salesforce and related to the contract.
        iae.account_name,
        iae.account_csm_segment,
        iae.cs_customer_tier,
        account_owner.name as account_owner_name,
        account_owner.is_currently_active as is_account_owner_active,
        account_owner.products as account_owner_products,
        mgr.manager_id as account_owner_manager_id,
        mgr.name as account_owner_manager_name,
        csm_user.name as csm_name,
        csm_user.email as csm_email,
        csm_mgr.name as csm_manager_name,
        csm_mgr.email as csm_manager_email,
        csm_smgr.name as csm_senior_manager_name,
        csm_smgr.email as csm_senior_manager_email,
        csm_user.segment as csm_segment,
        csm_user.title as csm_title,
        csm_user.sub_department as csm_sub_department,
        csm_user.region as csm_region,

        -- Terminations
        -- Fields related to the termination flow of the contract.
        -- Termination flow is initiated when there is going to be a termination. This are not set from the beginning of contract creation flow.
        ct.termination_reason,
        ct.termination_impact,
        ct.termination_type,
        ct.termination_description,
        ct.hris_termination_status,
        iff(contracts.contract_type_main in ('ic', 'eor'), contracts.termination_notice_days, null) as termination_notice_days,
        iff(contracts.contract_type_main in ('ic', 'eor'), contracts.termination_notice_days_group, null) as termination_notice_days_group,
        ct.contract_id is not null as has_termination_details, -- Make sure documentation reflects definition (vs. is_contract_terminated)
        ct.is_termination_addressable,
        ct.is_termination_executed,
        ct.is_terminated_via_ui_worker_termination_flow,
        ct.termination_end_date::date
        < least_ignore_nulls(contracts.created_at, milestones.activated_at)::date as was_terminated_before_activation,
        ct.termination_end_date,
        ct.termination_desired_end_date,
        ct.termination_created_at,
        ct.termination_updated_at,
        ct.ic_termination_initiated_by_side,
        ct.ic_termination_letter_created_at,
        ct.ic_termination_letter_signed_at,
        ct.ic_termination_letter_client_signed_at,
        ct.ic_termination_letter_worker_signed_at,
        ct.hris_termination_last_date_of_work,
        ct.hris_termination_client_confirmed_at,

        -- MSA Data
        -- Fields related to msa agreement of the contract.
        -- shield_msa for shielded ic, gp_client_agreement for gp, eor_msa for eor and peo_csa for peo contracts.
        msa.msa_type,
        msa.msa_admin_dash_link,
        msa.msa_effective_date,
        msa.msa_deel_signed_at,
        msa.msa_client_signed_at,
        msa.msa_created_at,
        msa.msa_updated_at,

        -- CDD Screenings
        -- Fields that are related to the cdd screening of the contract
        cdd1.cdd1_status,
        cdd1.cdd1_screening_number_per_organization,
        cdd1.cdd1_date_of_screening,
        cdd1.cdd1_created_at,
        cdd1.cdd1_updated_at,
        cdd2.cdd2_status,
        cdd2.cdd2_created_at,
        cdd2.cdd2_updated_at,

        -- Visa Data
        -- Fields that explain the migration status of the contractor
        coalesce(c_visas.is_visa_sponsored_by_deel, eor_contracts.has_work_visa, false) as has_work_visa,
        c_visas.is_visa_sponsored_by_deel,
        c_visas.case_type_id,
        c_visas.document_type_id,

        -- Contract Revenue
        -- Fields for revenue generated by the contract
        cr.unique_months_generating_revenue,
        cr.avg_monthly_revenue,
        cr.avg_monthly_saas_revenue_last_6_months,
        iff(contracts.contract_type_main = 'eor' and mobility_rev.eor_has_mobility_management_fee_revenue, true, null)
            as eor_has_mobility_management_fee_revenue,
        cr.total_revenue,
        cr.first_revenue_date,
        iff(cpm.contract_id is not null, true, false) as is_contract_payable_current_month,

        -- Contract Movements
        -- These fields are only filled if there is a following contract started after the original
        -- contract for the same hris_profile_id
        movements.contract_id_next,
        movements.contract_type_group_next,
        movements.contract_type_main_next,
        movements.days_to_reactivate,
        movements.reactivation_is_within_abs90_days,
        movements.is_activated_before_reactivation,
        movements.deactivated_at_next,
        movements.activated_at_next,

        -- Equity
        client_equity_tax.count_equity_tax_events_by_client,
        admin_equity_tax.count_equity_tax_events_by_deel_admin,

        -- Benefits offer and enrollment fields ONLY GP & EOR on 8 JULY 2025
        bf.is_healthcare_benefit_offered,
        bf.is_life_benefit_offered,
        bf.is_pension_benefit_offered,
        bf.is_meal_voucher_offered,
        bf.is_fertility_benefit_offered,
        bf.is_mental_health_benefit_offered,
        bf.is_enrolled_to_healthcare_benefit,
        bf.is_enrolled_to_life_benefit,
        bf.is_enrolled_to_pension_benefit,
        bf.is_enrolled_to_meal_voucher_benefit,
        bf.is_enrolled_to_fertility_benefit,
        bf.is_enrolled_to_mental_health_benefit,
        bf.is_healthcare_benefit_mandatory,
        bf.is_life_benefit_mandatory,
        bf.is_pension_benefit_mandatory,
        bf.is_meal_voucher_benefit_mandatory,
        bf.is_fertility_benefit_mandatory,
        bf.is_mental_health_benefit_mandatory,
        bf.is_ben_admin

    from
        -- Main Table
        contracts as contracts

        -- Object Mapping
        left join business_unit_contract_mapping as bucm
            on contracts.contract_type = bucm.contract_type
        left join {{ ref('base_team') }} as base_team
            on contracts.team_id = base_team.team_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contracts
            on contracts.contract_id = eor_contracts.contract_id
        left join {{ ref('stg_deel_peo__peo_contracts') }} as peo_contracts
            on contracts.contract_id = peo_contracts.deel_contract_id
        left join {{ ref('int_eor_contract_org_referential') }} as employee_org
            on contracts.contract_id = employee_org.employee_contract_id
        left join {{ ref('int_account_enriched') }} as iae
            on coalesce(base_team.organization_id, employee_org.organization_id) = iae.organization_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on coalesce(base_team.organization_id, employee_org.organization_id) = org.organization_id
        left join invoice_atts as iatts
            on base_team.organization_id = iatts.organization_id
        left join salesforce_owner as sf_owner
            on base_team.organization_id = sf_owner.organization_id

        -- Misc. Joins on Staging
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as eor_sow
            on
                eor_contracts.eor_contract_id = eor_sow.eor_contract_id
                and eor_sow.status = 'active'
        left join {{ ref('stg_deel_peo__peo_clients') }} as peo_clients
            on contracts.client_legal_entity_id = peo_clients.deel_entity_id
        left join {{ ref('stg_deel_public__seniority') }} as seniority
            on coalesce(contracts.seniority_id, eor_sow.seniority_id) = seniority.seniority_id
        left join {{ ref('stg_deel_mobility__subscriptions') }} as sub
            on contracts.contract_oid = sub.contract_oid
        left join {{ ref('stg_deel_public__work_statements') }} as work_statments
            on
                contracts.contract_id = work_statments.contract_id
                and work_statments.status = 'active'
                and work_statments.work_statement_id not in ('1641701', '1295272', '1533442')
                -- hotfix for two active work statements for same contract id
        left join {{ ref('stg_salesforce_deel__users') }} as account_owner
            on sf_owner.account_owner_id = account_owner.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as mgr
            on account_owner.manager_id = mgr.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as csm_user
            on iae.csm_id = csm_user.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as csm_mgr
            on csm_user.manager_id = csm_mgr.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as csm_smgr
            on csm_mgr.manager_id = csm_smgr.user_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws_pending
            on
                contracts.contract_id = ws_pending.contract_id
                and ws_pending.status = 'pending'
                and work_statments.work_statement_id not in ('1641701', '1295272', '1533442', '1613750')
        left join {{ ref('stg_deel_public__i9_sections_2') }} as i9_sections_2
            on contracts.employee_contract_id = i9_sections_2.contract_id
        left join {{ ref('stg_deel_public__i9_sections_1') }} as i9_sections_1
            on contracts.employee_contract_id = i9_sections_1.contract_id
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hpd
            on
                contracts.hris_profile_id = hpd.hris_profile_id
                and contracts.contract_id = hpd.primary_contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hris_profiles
            on contracts.hris_profile_id = hris_profiles.hris_profile_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on contracts.contract_id = shield_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_agreements') }} as shield_aggreements
            on shield_contracts.shield_agreement_datum_id = shield_aggreements.shield_agreement_id
        left join {{ ref('int_contract_country_mapping') }} as ccm
            on contracts.contract_id = ccm.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on ccm.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_public__profile') }} as emp
            on eor_contracts.employee_profile_id = emp.profile_id
        left join {{ ref('stg_deel_transitions__contract_transitions') }} as ctr_new
            on contracts.contract_oid = ctr_new.new_contract_oid --new contract can only be used one time for a transition
        left join {{ ref('stg_deel_transitions__contract_transitions') }} as ctr_old
            on
                contracts.contract_oid = ctr_old.old_contract_oid
                and ctr_old.transition_status != 'CANCELLED'
        left join health_insurance_enrollments as hie
            on contracts.contract_id = hie.contract_id
        left join {{ ref('stg_deel_public__cor_mutual_termination_agreements') }} as cormta
            on contracts.contract_id = cormta.contract_id

        -- Joins on Intermediate Models
        left join {{ ref('int_contract_milestone_dates') }} as milestones
            on contracts.contract_oid = milestones.contract_oid
        left join {{ ref('int_client_profile_to_contract_mapping') }} as client_profiles
            on contracts.contract_id = client_profiles.contract_id
        left join {{ ref('int_worker_profile_to_contract_mapping') }} as worker_profiles
            on contracts.contract_id = worker_profiles.contract_id
        left join {{ ref('int_w9_required_profiles') }} as required_contracts
            on contracts.contract_id = required_contracts.contract_id
        left join {{ ref('int_contract_terminations') }} as ct
            on contracts.contract_id = ct.contract_id
        left join {{ ref('int_eor_expected_pay_dates') }} as eor_pay_dates
            on eor_contracts.eor_id = eor_pay_dates.eor_id
        left join {{ ref('int_contract_hiring_objectives') }} as ho
            on contracts.contract_id = ho.contract_id
        left join {{ ref('int_contract_msa') }} as msa
            on contracts.contract_id = msa.contract_id
        left join {{ ref('int_employment_terms') }} as et
            on
                contracts.contract_id = et.contract_id
                and et.is_active_employment_term
        left join {{ ref('int_eors') }} as eors
            on contracts.eor_id = eors.eor_id
        left join {{ ref('int_contract_email_invitations') }} as inv
            on contracts.contract_id = inv.contract_id
        left join {{ ref('int_contract_movements') }} as movements
            on contracts.contract_id = movements.contract_id
        left join {{ ref('int_contract_payable_monthly') }} as cpm
            on
                contracts.contract_id = cpm.contract_id
                and date_trunc('month', current_date) = cpm.reporting_month
        left join {{ ref('int_fake_contract_flags') }} as fake
            on contracts.contract_id = fake.contract_id
        left join {{ ref('int_salary_insights_evaluation') }} as salary_insights
            on contracts.contract_id = salary_insights.contract_id

        -- Joins on CTE's
        left join tags
            on contracts.contract_id = tags.contract_id
        left join payg_work_submitted
            on contracts.contract_id = payg_work_submitted.contract_id
        left join has_benefit_flag
            on contracts.contract_id = has_benefit_flag.contract_id
        left join was_mass_upload_contract_flag as was_mass_upload
            on contracts.contract_id = was_mass_upload.contract_id
        left join has_background_check as has_background_check
            on contracts.contract_oid = has_background_check.contract_oid
        left join cdd1_screenings as cdd1
            on iae.organization_id = cdd1.organization_id
        left join cdd2_screenings as cdd2
            on iae.organization_id = cdd2.organization_id
        left join last_status_change as last_stat_change
            on contracts.contract_id = last_stat_change.contract_id
        left join start_date_buffer as start_date_buffer
            on
                contracts.country = start_date_buffer.country_code
                and contracts.contract_type in ('eor', 'employee')
        left join contracts_w_misclassification_signal as ms
            on contracts.contract_id = ms.contract_id
        left join contract_addons as addons
            on contracts.contract_id = addons.contract_id
        left join last_contract_per_worker as lcpw
            on contracts.contract_id = lcpw.contract_id
        left join contract_revenues as cr
            on contracts.contract_id = cr.contract_id
        left join embedded_contracts as embedded
            on ccm.client_legal_entity_id = embedded.payroll_legal_entity_id
        left join mobility_flags as mobility_rev
            on contracts.contract_id = mobility_rev.contract_id
        left join contract_field_skip_reasons as sr
            on contracts.contract_id = sr.contract_id
        left join contracts_through_api as api
            on contracts.contract_oid = api.contract_oid
        left join multirate_contracts as mrc
            on contracts.contract_id = mrc.contract_id
        left join draft_contracts as dc
            on contracts.contract_id = dc.contract_id
        left join abandoned_contracts as ac
            on contracts.contract_id = ac.contract_id
        left join int_contract_payment_aggregates as contract_payments
            on contracts.contract_id = contract_payments.contract_id
        left join int_mobility_contract_documents as c_visas
            on contracts.contract_oid = c_visas.contract_oid
        left join approval_framework as approval_framework
            on contracts.contract_id = approval_framework.contract_id
        left join person_identification as pi
            on contracts.contract_id = pi.contract_id
        left join deel_talent_candidates
            on
                coalesce(worker_profiles.email, eor_sow.employee_email) = deel_talent_candidates.email
                and coalesce(base_team.organization_id, employee_org.organization_id) = deel_talent_candidates.organization_id
                and contracts.created_at > deel_talent_candidates.created_at

        left join abandoned_ic_contract
            on contracts.contract_id = abandoned_ic_contract.contract_id
        left join client_submitted_equity_tax_events as client_equity_tax
            on contracts.contract_id = client_equity_tax.contract_id
        left join admin_submitted_equity_tax_events as admin_equity_tax
            on contracts.contract_id = admin_equity_tax.contract_id
        left join benefits_flags as bf
            on contracts.contract_id = bf.contract_id

        -- Joins on Seeds
        left join {{ ref('stg_seeds_countries') }} as org_country
            on iae.hq_country_iso_2_enriched = org_country.alpha_2
        left join {{ ref('stg_seeds_countries') }} as client_country
            on ccm.client_legal_entity_country = client_country.alpha_2
        left join {{ ref('stg_seeds_countries') }} as worker_country
            on ccm.worker_residential_country = worker_country.alpha_2
        left join {{ ref('stg_seeds_countries') }} as employment_country
            on ccm.contract_country = employment_country.alpha_2
        left join product_admin_tags
            on org.organization_id = product_admin_tags.organization_id
)

select *
from final

-- pipeline_error
qualify row_number() over (partition by contract_id order by created_at) = 1
