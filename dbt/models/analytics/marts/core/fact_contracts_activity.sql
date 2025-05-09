-- fact_contracts_activity.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    unique_key = 'unique_key',
    tags = ['daily', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    transient = false
) }}

with base as (
    select *
    from {{ ref('int_contract_activity_daily') }}
    where
        date <= current_date()
    {% if is_incremental() %} --noqa
        and date >= (select coalesce(max(date) - interval '2 day', '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

previous_year_values as (
    select
        c.date,
        c.contract_id,
        c.annualized_compensation_estimated,
        c.annualized_compensation_estimated_usd,
        c.annualized_earnings,
        c.annualized_earnings_usd
    from
        {{ ref('int_contract_activity_daily') }} as c
        -- for incremental reloads we only need to take the contract's last year rows
    {% if is_incremental() %} --noqa
            inner join base on
                c.contract_id = base.contract_id
                and c.date = base.date - interval '365 day'
    {% endif %} --noqa
),



final as (
    select
        -- Grouping is made according to context except Ids.
        -- Please follow this grouping when adding fields.

        -- Date ranges
        contracts_activity.unique_key,
        contracts_activity.date,
        case
            when
                contracts_activity.date = last_day(contracts_activity.date)
                and date_trunc('month', contracts_activity.date) != date_trunc('month', current_date())
                then 1
            when contracts_activity.date = current_date() then 1
            else 0
        end as is_month_last_day_or_now,

        -- IDs
        contracts_activity.contract_id,
        contracts_activity.contract_oid,
        contracts_activity.client_profile_id,
        contracts_activity.worker_profile_id,
        contracts_activity.organization_id,
        contracts_activity.hris_profile_id,
        contracts_activity.team_id,
        contracts_activity.contract_owning_legal_entity_id,
        contracts_activity.client_legal_entity_id,
        contracts_activity.worker_name_birthdate_id,

        -- Contract Core Info
        -- This group collects info mainly from the source contract table and for mainly fields that are common to all contract types.
        -- These fields are related to the contract itself
        contracts_activity.contract_type,
        contracts_activity.contract_type_main,
        contracts_activity.contract_type_group,
        contracts_activity.status as contract_status,
        contracts_activity.admin_dash_link,
        contracts_activity.job_title_name,
        contracts_activity.business_unit,
        contracts_activity.primary_product_code,
        contracts_activity.contract_country,
        contracts_activity.contract_state,
        contracts_activity.client_legal_entity_country,
        contracts_activity.contract_owning_legal_entity_country,
        contracts_activity.contract_owning_legal_entity_deel_region,
        contracts_activity.employment_country,
        contracts_activity.employment_state_final,
        contracts_activity.is_usp_embedded_contract,
        contracts_activity.is_contract_created_via_api,
        contracts_activity.is_likely_fake_contract,
        contracts_activity.is_contract_created_via_deel_talent,
        contracts_activity.rank_of_contract,

        -- Contract Main Milestones
        -- This group is for main milestone points of a contract within its whole lifecycle.
        contracts_activity.created_at,
        contracts_activity.invitation_date,
        contracts_activity.sign_up_date,
        contracts_activity.additional_docs_submitted_date,
        contracts_activity.compliance_docs_submitted_date,
        contracts_activity.bank_details_completed_date,
        contracts_activity.worker_signed_at,
        contracts_activity.client_signed_at,
        contracts_activity.first_work_date,
        contracts_activity.last_work_date,
        contracts_activity.last_login_date,
        contracts_activity.actual_end_date,
        contracts_activity.expected_end_date,
        contracts_activity.end_date,
        contracts_activity.activated_at,
        contracts_activity.deactivated_at,
        contracts_activity.is_active_on_date,
        contracts_activity.is_contract_created_on_date,
        contracts_activity.is_new_on_date as is_new_contract,
        contracts_activity.is_worker_invited_on_date,
        contracts_activity.is_sign_up_completed_on_date,
        contracts_activity.is_additional_docs_completed_on_date,
        contracts_activity.is_compliance_docs_completed_on_date,
        contracts_activity.is_bank_details_completed_on_date,
        contracts_activity.is_worker_signature_completed_on_date,
        contracts_activity.is_client_signature_completed_on_date,
        contracts_activity.is_first_day_of_work,
        contracts_activity.is_last_day_of_work,
        contracts_activity.is_last_day_of_login,
        contracts_activity.is_contract_ended_on_date,
        contracts_activity.has_time_off_activity_last_180d,

        -- Contract IC specific info
        -- Fields related to the contract itself and specific to IC contracts
        contracts_activity.ic_is_contract_payable_current_month,
        contracts_activity.is_abandoned_ic_contract_on_date,
        contracts_activity.ic_has_misclassification_signal,
        contracts_activity.ic_is_paid_outside_of_deel,
        contracts_activity.ic_is_multirate_active_on_date,
        contracts_activity.has_multiple_signatories,
        contracts_activity.count_total_invoices_paid_at_per_worker,
        contracts_activity.cor_count_automatic_approvals_on_date,
        contracts_activity.cor_count_manual_approvals_on_date,

        -- Contract EOR specific info
        -- Fields related to the contract itself and specific to EOR contracts
        contracts_activity.eor_name,
        contracts_activity.eor_has_work_visa,
        contracts_activity.eor_type,
        contracts_activity.eor_termination_type,
        contracts_activity.eor_employment_country,
        contracts_activity.eor_is_payroll_active,
        contracts_activity.eor_is_internal,

        -- Addon/Feature
        contracts_activity.is_shielded,
        contracts_activity.is_cor_lite,
        contracts_activity.ic_is_premium_active_on_date,
        contracts_activity.has_mobility_management_fee_subscription,
        contracts_activity.has_background_check,
        contracts_activity.ic_is_eligible_for_advance_on_date,
        contracts_activity.has_nda_active_on_date,
        contracts_activity.has_dpa_active_on_date,
        contracts_activity.has_hofy_active_on_date,
        contracts_activity.has_travel_insurance_active_on_date,
        contracts_activity.has_coworking_accesses_active_on_date,
        contracts_activity.has_provided_equipment_active_on_date,
        contracts_activity.has_ic_health_insurance_on_date,

        -- Employment Terms
        -- Fields related to compensation data of the contract.
        contracts_activity.job_title,
        contracts_activity.job_title_clean,
        contracts_activity.job_title_clean_grouped,
        contracts_activity.seniority_level_clean,
        contracts_activity.is_job_title_extracted,
        contracts_activity.is_seniority_level_reliable,
        contracts_activity.is_seniority_level_extracted,
        contracts_activity.is_hourly_compensation,
        contracts_activity.compensation_currency,
        contracts_activity.compensation_scale,
        contracts_activity.compensation_rate,
        contracts_activity.compensation_rate_usd,
        contracts_activity.annualized_compensation_estimated,
        pyv.annualized_compensation_estimated as annualized_compensation_estimated_365d_ago,
        contracts_activity.annualized_compensation_estimated_usd,
        pyv.annualized_compensation_estimated_usd as annualized_compensation_estimated_usd_365d_ago,
        contracts_activity.annualized_earnings,
        pyv.annualized_earnings as annualized_earnings_365d_ago,
        contracts_activity.annualized_earnings_usd,
        pyv.annualized_earnings_usd as annualized_earnings_usd_365d_ago,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have. Shows the latest payment cycle details.
        contracts_activity.payment_cycle_scale,
        contracts_activity.first_payment_at,
        contracts_activity.last_payment_at,
        contracts_activity.is_first_day_of_payment,
        contracts_activity.is_last_day_of_payment,

        -- Worker Fields
        -- Fields related to the information about the worker profile of the contract.
        contracts_activity.worker_name,
        contracts_activity.worker_email,
        contracts_activity.worker_country,
        contracts_activity.worker_date_of_birth,
        contracts_activity.worker_gender,
        contracts_activity.worker_citizen_country,
        contracts_activity.worker_residential_country,
        contracts_activity.worker_tax_residence_country,
        contracts_activity.is_working_remotely,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        contracts_activity.client_name,
        contracts_activity.client_email,
        contracts_activity.client_country,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        contracts_activity.company_name,
        contracts_activity.hiring_country,
        contracts_activity.organization_country_code,
        contracts_activity.company_size_segment,
        contracts_activity.company_segment,
        contracts_activity.industry,
        contracts_activity.org_first_payment_date as first_payment_date,
        contracts_activity.deel_hr_access_status_changed_at,

        -- Salesforce fields
        -- Fields that are coming from salesforce and related to the contract.
        contracts_activity.account_owner_id,
        contracts_activity.account_id,
        contracts_activity.account_name,
        contracts_activity.account_owner_name,
        contracts_activity.account_csm_segment,
        contracts_activity.csm_name,
        contracts_activity.csm_email,
        contracts_activity.cs_customer_tier,
        contracts_activity.account_owner_manager_name

    from base as contracts_activity
        left join previous_year_values as pyv
            on
                contracts_activity.contract_id = pyv.contract_id
                and pyv.date = contracts_activity.date - interval '365 days'
    where contracts_activity.contract_id > 0
)

select *
from final
