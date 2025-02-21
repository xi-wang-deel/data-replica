-- fact_contracts_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    tags = ['daily']
) }}

with final as (
    select
        -- Grouping is made according to context except Ids.
        -- Please follow this grouping when adding fields.

        -- Date ranges
        unique_key,
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now,

        -- IDs
        contract_id,
        contract_oid,
        client_profile_id,
        worker_profile_id,
        organization_id,
        hris_profile_id,
        team_id,
        contract_owning_legal_entity_id,
        client_legal_entity_id,

        -- Contract Core Info
        -- This group collects info mainly from the source contract table and for mainly fields that are common to all contract types.
        -- These fields are related to the contract itself
        contract_type,
        contract_type_main,
        contract_type_group,
        status as contract_status,
        admin_dash_link,
        job_title_name,
        business_unit,
        primary_product_code,
        contract_country,
        contract_state,
        client_legal_entity_country,
        contract_owning_legal_entity_country,
        contract_owning_legal_entity_deel_region,
        employment_country,
        employment_state_final,
        is_usp_embedded_contract,
        is_contract_created_via_api,
        is_likely_fake_contract,

        -- Contract Main Milestones
        -- This group is for main milestone points of a contract within its whole lifecycle.
        created_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        worker_signed_at,
        client_signed_at,
        first_work_date,
        last_work_date,
        last_login_date,
        actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        is_active_on_date,
        is_contract_created_on_date,
        is_new_on_date as is_new_contract,
        is_worker_invited_on_date,
        is_sign_up_completed_on_date,
        is_additional_docs_completed_on_date,
        is_compliance_docs_completed_on_date,
        is_bank_details_completed_on_date,
        is_worker_signature_completed_on_date,
        is_client_signature_completed_on_date,
        is_first_day_of_work,
        is_last_day_of_work,
        is_last_day_of_login,
        is_contract_ended_on_date,
        has_time_off_activity_last_90d,

        -- Contract IC specific info
        -- Fields related to the contract itself and specific to IC contracts
        ic_is_contract_payable_current_month,
        is_abandoned_ic_contract_on_date,
        ic_has_misclassification_signal,
        ic_is_paid_outside_of_deel,
        ic_is_multirate_active_on_date,
        has_multiple_signatories,
        count_total_invoices_paid_at_per_worker,
        cor_count_automatic_approvals_on_date,
        cor_count_manual_approvals_on_date,

        -- Contract EOR specific info
        -- Fields related to the contract itself and specific to EOR contracts
        eor_name,
        eor_has_work_visa,
        eor_type,
        eor_termination_type,
        eor_employment_country,
        eor_is_payroll_active,
        eor_is_internal,

        -- Addon/Feature
        is_shielded,
        ic_is_premium_active_on_date,
        has_mobility_management_fee_subscription,
        has_background_check,
        ic_is_eligible_for_advance_on_date,
        has_nda_active_on_date,
        has_dpa_active_on_date,
        has_hofy_active_on_date,
        has_travel_insurance_active_on_date,
        has_coworking_accesses_active_on_date,
        has_provided_equipment_active_on_date,
        has_ic_health_insurance_on_date,


        -- Employment Terms
        -- Fields related to compensation data of the contract.
        job_title,
        job_title_clean,
        job_title_clean_grouped,
        seniority_level_clean,
        is_job_title_extracted,
        is_seniority_level_reliable,
        is_seniority_level_extracted,
        is_hourly_compensation,
        compensation_currency,
        compensation_scale,
        case
            when organization_id = '3536' then null
            else compensation_rate
        end as compensation_rate,
        case
            when organization_id = '3536' then null
            else compensation_rate_usd
        end as compensation_rate_usd,
        case
            when organization_id = '3536' then null
            else annualized_compensation_estimated
        end as annualized_compensation_estimated,
        case
            when organization_id = '3536' then null
            else lag(annualized_compensation_estimated, 365, null) over (partition by contract_id order by date)
        end as annualized_compensation_estimated_365d_ago,
        case
            when organization_id = '3536' then null
            else annualized_compensation_estimated_usd
        end as annualized_compensation_estimated_usd,
        case
            when organization_id = '3536' then null
            else lag(annualized_compensation_estimated_usd, 365, null) over (partition by contract_id order by date)
        end as annualized_compensation_estimated_usd_365d_ago,
        case
            when organization_id = '3536' then null
            else annualized_earnings
        end as annualized_earnings,
        case
            when organization_id = '3536' then null
            else lag(annualized_earnings, 365, null) over (partition by contract_id order by date)
        end as annualized_earnings_365d_ago,
        case
            when organization_id = '3536' then null
            else annualized_earnings_usd
        end as annualized_earnings_usd,
        case
            when organization_id = '3536' then null
            else lag(annualized_earnings_usd, 365, null) over (partition by contract_id order by date)
        end as annualized_earnings_usd_365d_ago,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have. Shows the latest payment cycle details.
        payment_cycle_scale,
        first_payment_at,
        last_payment_at,
        is_first_day_of_payment,
        is_last_day_of_payment,

        -- Worker Fields
        -- Fields related to the information about the worker profile of the contract.
        worker_name,
        worker_email,
        worker_country,
        worker_date_of_birth,
        worker_gender,
        worker_citizen_country,
        worker_residential_country,
        worker_tax_residence_country,
        is_working_remotely,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        client_name,
        client_email,
        client_country,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        company_name,
        hiring_country,
        organization_country_code,
        company_size_segment,
        company_segment,
        industry,
        org_first_payment_date as first_payment_date,
        deel_hr_access_status_changed_at,

        -- Salesforce fields
        -- Fields that are coming from salesforce and related to the contract.
        account_owner_id,
        account_id,
        account_name,
        account_owner_name,
        account_csm_segment,
        csm_name,
        csm_email,
        cs_customer_tier,
        account_owner_manager_name

    from {{ ref('int_contract_activity_daily') }}
    where contract_id > 0
)

select *
from final
