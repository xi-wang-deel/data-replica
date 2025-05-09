-- int_contract_activity_daily.sql

{{ config(
    materialized = 'incremental',
    schema = 'contracts',
    snowflake_warehouse = 'TRANSFORMING_S',
    unique_key = 'unique_key',
    tags = ['daily', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    transient = false
) }}

-- Creating Date Spine
with date_base as (
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where
        date <= current_date()
    {% if is_incremental() %} --noqa
        and date >= (select coalesce(max(date) - interval '2 day', '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

-- Getting contract milestone details
contract_milestone_details as (
    select
        c.contract_oid,
        c.contract_id,
        c.created_at,
        c.worker_signed_at,
        c.client_signed_at,
        c.start_date as first_work_date,
        c.hris_termination_last_date_of_work as last_work_date,
        c.activated_at,
        c.deactivated_at,
        c.actual_end_date,
        c.end_date,
        c.invitation_date,
        c.sign_up_date,
        c.additional_docs_submitted_date,
        c.compliance_docs_submitted_date,
        c.bank_details_completed_date,
        date(least_ignore_nulls(c.created_at, c.activated_at)) as custom_start_date,
        date(greatest_ignore_nulls(c.termination_end_date, coalesce(c.deactivated_at, current_date()))) as custom_end_date
    from {{ ref('int_contracts') }} as c
    where c.contract_type_main is not null
),

-- Getting employment terms
employment_terms as (
    select
        contract_id,
        job_title,
        job_title_clean,
        to_varchar(job_title_clean_grouped) as job_title_clean_grouped,
        seniority_level_clean,
        is_seniority_level_reliable,
        is_seniority_level_extracted,
        is_job_title_extracted,
        is_hourly_compensation,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        annualized_compensation_estimated,
        annualized_earnings,
        effective_from,
        effective_to
    from {{ ref('int_employment_terms_scd') }}
    --where organization_id = 3536  -- todo: ask Marlon to change this to !=
),

invoices as (
    {{ dbt_utils.union_relations([ref('int_child_invoices'), ref('int_payment_statements'), ref('int_credit_notes') ]) }} --noqa
),

-- Invoices belonging to ic contractors
contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id,
        organization_id,
        count(*) as count_total_invoices_paid_at
    from invoices
    where
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3
),

-- Advance eligibility over time
advance_eligibility as (
    select distinct
        contractor_id::string as contractor_id,
        validity_start_at::date as validity_start_date,
        lead(validity_start_date) over (partition by contractor_id order by validity_start_at) as next_validity_start_date,
        iff(next_validity_start_date = validity_end_at::date, dateadd(day, -1, validity_end_at::date), validity_end_at::date) as validity_end_date -- in September 2023 interval ended and started in the same date for 26 ICs, this produced duplicates in the final query. The following logic handles such cases and ends interval day before if end and start are the same date
    from {{ ref('stg_deel_public__advance_eligibility_intervals') }}
    where
        validity_start_at != validity_end_at
        or validity_end_at is null
),

-- Active eor payrolls
active_eor_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('stg_deel_public__payrolls') }} as p
        inner join {{ ref('int_date') }} as d
            on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'locked', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

-- Contract Payments
int_contract_payment_aggregates as (
    select
        contract_id,
        last_payment_at,
        is_parent_invoice
    from {{ ref('int_contract_payment_aggregates') }}
    qualify row_number() over (partition by contract_id order by cycle_start_date desc) = 1
),

-- Background Checks
background_checks as (
-- The qualify is to get rid of duplicated contract ids in the background checks table
    select
        bc.created_at,
        bc.contract_oid
    from {{ ref('stg_deel_verifications__background_checks') }} as bc
    qualify
        row_number() over (partition by bc.contract_oid order by bc.created_at asc) = 1
),

-- Active contract addons
addons_aggregated as (
    select
        contract_id,
        reporting_date,
        max(coalesce(product_type = 'nda', false)) as has_nda_active_on_date,
        max(coalesce(product_type = 'dpa', false)) as has_dpa_active_on_date,
        max(coalesce(product_type = 'hofy', false)) as has_hofy_active_on_date,
        max(coalesce(product_type = 'travel_insurance', false)) as has_travel_insurance_active_on_date,
        max(coalesce(product_type = 'coworking_accesses', false)) as has_coworking_accesses_active_on_date,
        max(coalesce(product_type = 'provided_equipment', false)) as has_provided_equipment_active_on_date,
        max(coalesce(product_type = 'ic_health_insurance', false)) as has_ic_health_insurance_on_date
    from
        {{ ref('int_contract_addon_daily') }}
    group by 1, 2
),

-- time off activity
time_offs as (
    select
        reporting_date,
        contract_id,
        has_time_off_activity_last_180d
    from {{ ref('int_contract_time_off_daily') }}
),

-- COR approvals
cor_approvals as (
    select
        created_at::date as created_at,
        contract_id,
        count(case when approval_type = 'automatic' then cor_provider_signature_event_id end) as cor_count_automatic_approvals_on_date,
        count(case when approval_type = 'manual' then cor_provider_signature_event_id end) as cor_count_manual_approvals_on_date
    from {{ ref('stg_deel_public__cor_provider_signature_events') }}
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,

        -- IDs
        c.contract_oid,
        c.contract_id,
        contracts.client_profile_id,
        client_entity.client_legal_entity_id,
        owning_entity.contract_owning_legal_entity_id,
        contracts.worker_profile_id,
        contracts.organization_id,
        contracts.team_id,
        contracts.hris_profile_id,
        contracts.eor_id,
        contracts.worker_name_birthdate_id,

        -- Contract Core Info
        contracts.contract_type,
        contracts.contract_type_main,
        contracts.contract_type_group,
        contracts.status,
        contracts.admin_dash_link,
        contracts.job_title_name,
        contracts.contract_country,
        contracts.contract_state,
        client_entity.client_legal_entity_country,
        owning_entity.contract_owning_legal_entity_country,
        country.deel_region as contract_owning_legal_entity_deel_region,
        contracts.employment_country,
        contracts.employment_state_final,
        contracts.business_unit,
        contracts.primary_product_code,
        contracts.is_usp_embedded_contract,
        contracts.is_contract_created_via_api,
        contracts.is_initiating_contract_of_transition_flow,
        contracts.is_created_through_contract_transition_flow,
        contracts.is_contract_created_via_deel_talent,
        contracts.is_likely_fake_contract,
        contracts.rank_of_contract,

        -- Contract Main Milestones
        c.created_at,
        c.invitation_date,
        c.sign_up_date,
        c.additional_docs_submitted_date,
        c.compliance_docs_submitted_date,
        c.bank_details_completed_date,
        c.worker_signed_at,
        c.client_signed_at,
        c.first_work_date,
        c.last_work_date,
        contracts.worker_last_login_at as last_login_date,
        contracts.actual_end_date,
        contracts.expected_end_date,
        contracts.end_date,
        c.activated_at,
        c.deactivated_at,
        datediff('day', d.date, c.deactivated_at) as days_to_deactivation,
        d.date = c.created_at::date as is_contract_created_on_date,
        d.date = c.activated_at::date as is_new_on_date,
        iff(d.date between date(c.activated_at) and coalesce(date(c.deactivated_at), current_date()), true, false) as is_active_on_date,
        iff(contracts.effective_date <= d.date, true, false) as is_effective,
        d.date = c.invitation_date::date as is_worker_invited_on_date,
        d.date = c.sign_up_date::date as is_sign_up_completed_on_date,
        d.date = c.additional_docs_submitted_date::date as is_additional_docs_completed_on_date,
        d.date = c.compliance_docs_submitted_date::date as is_compliance_docs_completed_on_date,
        d.date = c.bank_details_completed_date::date as is_bank_details_completed_on_date,
        d.date = c.worker_signed_at::date as is_worker_signature_completed_on_date,
        d.date = c.client_signed_at::date as is_client_signature_completed_on_date,
        d.date = c.first_work_date::date as is_first_day_of_work,
        d.date = c.last_work_date::date as is_last_day_of_work,
        d.date = contracts.worker_last_login_at::date as is_last_day_of_login,
        d.date = c.end_date::date as is_contract_ended_on_date, -- Separate end_date and last_day_of_work. But latter is GP/HRIS only

        -- Contract IC specific info
        iff(cpm.contract_id is not null and cpm.is_payable = true, true, false) as ic_is_contract_payable_current_month,
        coalesce(
            contracts.contract_type_main = 'ic' and d.date > dateadd(month, 4, cp.last_payment_at) and coalesce(cp.is_parent_invoice, false) = false,
            false
        ) as is_abandoned_ic_contract_on_date,
        contracts.ic_has_misclassification_signal,
        contracts.ic_is_paid_outside_of_deel,
        iff(mca.contract_id is not null, true, false) as ic_is_multirate_active_on_date,
        coalesce(ci.count_total_invoices_paid_at, 0) as count_total_invoices_paid_at_per_worker,
        coalesce(cor_approvals.cor_count_automatic_approvals_on_date, 0) as cor_count_automatic_approvals_on_date,
        coalesce(cor_approvals.cor_count_manual_approvals_on_date, 0) as cor_count_manual_approvals_on_date,
        ic_contracts.has_multiple_signatories,

        -- Contract EOR specific info
        eor.eor_name,
        contracts.eor_has_work_visa,
        eor.eor_type,
        et.type as eor_termination_type,
        eor_contracts.employment_country as eor_employment_country,
        iff(p.eor_contract_id is null, false, true) as eor_is_payroll_active,
        eor.is_internal as eor_is_internal,
        ec.exclusivity_end as eor_exclusivity_end,

        -- Contract Addons/Features
        contracts.is_shielded,
        ic_contracts.is_cor_lite,
        iff(premium.contract_id is not null, true, false) as ic_is_premium_active_on_date,
        contracts.has_mobility_management_fee_subscription,
        eor_contracts.has_mobility_revenue,
        contracts.has_background_check,
        iff(
            advance_eligibility.contractor_id is null,
            null,
            iff(contracts.contract_type_main = 'ic' and advance_eligibility.contractor_id is not null, true, false)
        ) as ic_is_eligible_for_advance_on_date,
        coalesce(addons.has_nda_active_on_date, false) as has_nda_active_on_date,
        coalesce(addons.has_dpa_active_on_date, false) as has_dpa_active_on_date,
        coalesce(addons.has_hofy_active_on_date, false) as has_hofy_active_on_date,
        coalesce(addons.has_travel_insurance_active_on_date, false) as has_travel_insurance_active_on_date,
        coalesce(addons.has_coworking_accesses_active_on_date, false) as has_coworking_accesses_active_on_date,
        coalesce(addons.has_provided_equipment_active_on_date, false) as has_provided_equipment_active_on_date,
        coalesce(addons.has_ic_health_insurance_on_date, false) as has_ic_health_insurance_on_date,

        -- Employment Terms
        emp_terms.job_title,
        emp_terms.job_title_clean,
        emp_terms.job_title_clean_grouped,
        emp_terms.seniority_level_clean,
        emp_terms.is_seniority_level_reliable,
        emp_terms.is_seniority_level_extracted,
        emp_terms.is_job_title_extracted,
        emp_terms.is_hourly_compensation,
        emp_terms.compensation_currency,
        emp_terms.compensation_scale,
        emp_terms.compensation_rate,
        round(emp_terms.compensation_rate / fx_t.fx_rate, 2) as compensation_rate_usd,
        emp_terms.annualized_compensation_estimated,
        round(emp_terms.annualized_compensation_estimated / fx_t.fx_rate, 2) as annualized_compensation_estimated_usd,
        emp_terms.annualized_earnings,
        round(emp_terms.annualized_earnings / fx_t.fx_rate, 2) as annualized_earnings_usd,


        -- Payments and Invoices
        -- Shows the latest payment cycle details
        contracts.payment_cycle_scale,
        contracts.first_payment_at,
        contracts.last_payment_at,
        d.date = contracts.first_payment_at::date as is_first_day_of_payment,
        d.date = contracts.last_payment_at::date as is_last_day_of_payment,

        -- Worker Fields
        contracts.worker_name,
        contracts.worker_email,
        contracts.worker_country,
        hris.date_of_birth as worker_date_of_birth,
        cpi.gender_clean as worker_gender,
        contracts.worker_citizen_country,
        contracts.worker_residential_country,
        contracts.worker_tax_residence_country,
        contracts.is_working_remotely,
        time_offs.has_time_off_activity_last_180d,

        -- Client fields
        contracts.client_name,
        contracts.client_email,
        contracts.client_country,

        -- Organizations
        contracts.company_name,
        coalesce(
            iff(contracts.billing_country_code = 'Unknown', null, contracts.billing_country_code),
            iff(contracts.legal_entity_country_code = 'Unknown', null, contracts.legal_entity_country_code),
            contracts.contract_country
        ) as hiring_country,
        contracts.organization_country_code,
        contracts.company_size_segment,
        contracts.company_segment,
        contracts.industry,
        contracts.org_first_payment_date,
        contracts.deel_hr_access_status_changed_at,

        -- Salesforce Fields
        contracts.account_owner_id,
        contracts.account_id,
        contracts.account_name,
        contracts.account_owner_name,
        contracts.account_csm_segment,
        contracts.csm_name,
        contracts.csm_email,
        contracts.cs_customer_tier,
        contracts.account_owner_manager_name,

        -- Terminations
        d.date = contracts.termination_end_date as is_terminated,
        d.date = contracts.termination_end_date and contracts.is_termination_addressable = true as is_termination_addressable
    from date_base as d
        inner join contract_milestone_details as c
            on d.date between date(c.custom_start_date) and date(c.custom_end_date)
        inner join {{ ref('int_contracts') }} as contracts
            on c.contract_oid = contracts.contract_oid
        left join {{ ref('int_contract_legal_entity_scd') }} as owning_entity
            on
                c.contract_id = owning_entity.contract_id
                and d.date between owning_entity.effective_from and owning_entity.effective_to
        left join {{ ref('int_contract_client_entity_scd') }} as client_entity
            on
                c.contract_id = client_entity.contract_id
                and d.date between client_entity.effective_from and client_entity.effective_to
        left join employment_terms as emp_terms
            on
                c.contract_id = emp_terms.contract_id
                and d.date between date(emp_terms.effective_from) and coalesce(date(emp_terms.effective_to), current_date)
        -- Joins to the staging layer
        left join {{ ref('stg_seeds_countries') }} as country
            on owning_entity.contract_owning_legal_entity_country = country.alpha_2

        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        -- Joins to the intermediate layer
        left join {{ ref('int_eors') }} as eor
            on ec.eor_id = eor.eor_id
        left join {{ ref('int_eor_contracts') }} as eor_contracts
            on c.contract_id = eor_contracts.contract_id
        left join {{ ref('int_eor_termination_flows') }} as et
            on
                eor_contracts.eor_contract_id = et.eor_contract_id
                and et.status != 'CANCELLED'
        left join {{ ref('int_premium_activity') }} as premium
            on
                c.contract_id = premium.contract_id
                and d.date = premium.date
        left join {{ ref('int_contract_payable_monthly') }} as cpm
            on
                c.contract_id = cpm.contract_id
                and date_trunc('month', d.date) = cpm.reporting_month
        left join {{ ref('int_hris_profiles') }} as hris
            on contracts.hris_profile_id = hris.hris_profile_id
        left join {{ ref('int_multirate_contract_activation') }} as mca
            on
                contracts.contract_id = mca.contract_id
                and d.date between mca.activated_at and coalesce(mca.deactivated_at, current_date)
        left join {{ ref('int_forex') }} as fx_t
            on
                d.date = fx_t.conversion_date
                and emp_terms.compensation_currency = fx_t.to_currency
        left join {{ ref('stg_sensitive_internal__contract_personal_information') }} as cpi
            on contracts.contract_id = cpi.contract_id
        left join {{ ref('int_ic_contracts') }} as ic_contracts
            on contracts.contract_id = ic_contracts.contract_id


        -- Joins to the CTEs
        left join int_contract_payment_aggregates as cp
            on c.contract_id = cp.contract_id
        left join contractor_invoices_paid_at as ci
            on
                contracts.worker_profile_id = ci.contractor_profile_id
                and d.date = ci.date
                and coalesce(contracts.organization_id, 0) = coalesce(ci.organization_id, 0)
        left join active_eor_payrolls as p
            on
                eor_contracts.eor_contract_id = p.eor_contract_id
                and d.date = p.date
        left join advance_eligibility as advance_eligibility
            on
                contracts.worker_profile_id::string = advance_eligibility.contractor_id
                and d.date between advance_eligibility.validity_start_date and coalesce(advance_eligibility.validity_end_date, current_date())
        left join background_checks as bc
            on
                c.contract_oid = bc.contract_oid
                and d.date >= bc.created_at
                and contracts.status not in ('completed', 'user_cancelled', 'cancelled')
        left join addons_aggregated as addons
            on
                c.contract_id = addons.contract_id
                and d.date = addons.reporting_date
        left join time_offs
            on
                contracts.contract_id = time_offs.contract_id
                and d.date = time_offs.reporting_date
        left join cor_approvals as cor_approvals
            on
                contracts.contract_id = cor_approvals.contract_id
                and d.date = cor_approvals.created_at
    where d.date <= current_date
)

select *
from final
order by 2 -- order by date to improve query performance in downstream models (joins and filters mostly done on date)
