-- fact_contracts_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'contracts',
    tags = ['daily']
) }}

with addons_aggregated as (
    select
        contract_id,
        reporting_date,
        max(coalesce(product_type = 'nda', false)) as has_nda_active,
        max(coalesce(product_type = 'dpa', false)) as has_dpa_active,
        max(coalesce(product_type = 'hofy', false)) as has_hofy_active,
        max(coalesce(product_type = 'travel_insurance', false)) as has_travel_insurance_active,
        max(coalesce(product_type = 'coworking_accesses', false)) as has_coworking_accesses_active,
        max(coalesce(product_type = 'provided_equipment', false)) as has_provided_equipment_active
    from
        {{ ref('int_contract_addon_daily') }}
    group by 1, 2
),

final as (
    select
        -- Grouping is made according to context except Ids.
        -- Please follow this grouping when adding fields.

        -- Date ranges
        aca.unique_key,
        aca.date,
        case
            when aca.date = last_day(aca.date) and date_trunc('month', aca.date) != date_trunc('month', current_date()) then 1
            when aca.date = current_date() then 1
            else 0
        end as is_month_last_day_or_now,

        -- IDs
        aca.contract_id,
        aca.contract_oid,
        aca.client_profile_id,
        aca.worker_profile_id,
        aca.organization_id,
        aca.hris_profile_id,
        aca.team_id,

        -- Contract Core Info
        -- This group collects info mainly from the source contract table and for mainly fields that are common to all contract types.
        -- These fields are related to the contract itself
        aca.contract_type,
        aca.contract_type_main,
        aca.contract_type_group,
        aca.status as contract_status,
        aca.admin_dash_link,
        aca.job_title_name,
        aca.country,
        aca.state,
        aca.is_usp_embedded_contract,

        -- Contract Main Milestones
        -- This group is for main milestone points of a contract within its whole lifecycle.
        aca.created_at,
        aca.invitation_date,
        aca.sign_up_date,
        aca.additional_docs_submitted_date,
        aca.compliance_docs_submitted_date,
        aca.bank_details_completed_date,
        aca.worker_signed_at,
        aca.client_signed_at,
        aca.first_work_date,
        aca.last_work_date,
        aca.last_login_date,
        aca.actual_end_date,
        aca.end_date,
        aca.activated_at,
        aca.deactivated_at,
        aca.is_active_on_date,
        aca.is_contract_created_on_date,
        aca.is_new_on_date as is_new_contract,
        aca.is_worker_invited_on_date,
        aca.is_sign_up_completed_on_date,
        aca.is_additional_docs_completed_on_date,
        aca.is_compliance_docs_completed_on_date,
        aca.is_bank_details_completed_on_date,
        aca.is_worker_signature_completed_on_date,
        aca.is_client_signature_completed_on_date,
        aca.is_first_day_of_work,
        aca.is_last_day_of_work,
        aca.is_last_day_of_login,
        aca.is_contract_ended_on_date,

        -- Contract IC specific info
        -- Fields related to the contract itself and specific to IC contracts
        aca.ic_is_contract_payable_current_month,
        aca.is_abandoned_ic_contract_on_date,
        aca.ic_has_misclassification_signal as has_misclassification_signal,
        aca.ic_is_paid_outside_of_deel as is_paid_outside_of_deel,
        aca.count_total_invoices_paid_at_per_worker,

        -- Contract EOR specific info
        -- Fields related to the contract itself and specific to EOR contracts
        aca.eor_name,
        aca.eor_has_work_visa,
        aca.eor_type,
        aca.eor_termination_type,
        aca.employment_country,
        aca.is_payroll_active,
        aca.is_internal as eor_is_internal,

        -- Addon/Feature
        aca.is_shielded,
        aca.ic_is_premium_active_on_date,
        aca.has_mobility_management_fee_subscription,
        aca.has_background_check,
        aca.ic_is_eligible_for_advance_on_date,
        coalesce(addons.has_nda_active, false) as has_nda_active,
        coalesce(addons.has_dpa_active, false) as has_dpa_active,
        coalesce(addons.has_hofy_active, false) as has_hofy_active,
        coalesce(addons.has_travel_insurance_active, false) as has_travel_insurance_active,
        coalesce(addons.has_coworking_accesses_active, false) as has_coworking_accesses_active,
        coalesce(addons.has_provided_equipment_active, false) as has_provided_equipment_active,

        -- Employment Terms
        -- Fields related to compensation data of the contract.
        aca.job_title,
        aca.job_title_clean,
        aca.job_title_clean_grouped as job_title_group,
        aca.seniority_level_clean,
        aca.is_job_title_extracted,
        aca.is_seniority_level_reliable,
        aca.is_seniority_level_extracted,
        aca.is_hourly_compensation,
        aca.compensation_currency,
        aca.compensation_scale,
        case
            when aca.organization_id = '3536' then null
            else aca.compensation_rate
        end as compensation_rate,
        case
            when aca.organization_id = '3536' then null
            else aca.compensation_rate_usd
        end as compensation_rate_usd,
        case
            when aca.organization_id = '3536' then null
            else aca.annualized_compensation_estimated
        end as annualized_compensation_estimated,
        case
            when aca.organization_id = '3536' then null
            else aca.annualized_compensation_estimated_usd
        end as annualized_compensation_estimated_usd,
        case
            when aca.organization_id = '3536' then null
            else aca.annualized_earnings
        end as annualized_earnings,
        case
            when aca.organization_id = '3536' then null
            else aca.annualized_earnings_usd
        end as annualized_earnings_usd,
        case
            when aca.organization_id = '3536' then null
            else lag(aca.annualized_earnings_usd, 365, null) over (partition by aca.contract_id order by aca.date)
        end as annualized_earnings_usd_365d_ago,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have. Shows the latest payment cycle details.
        aca.payment_cycle_scale,
        aca.first_payment_at,
        aca.last_payment_at,
        aca.is_first_day_of_payment,
        aca.is_last_day_of_payment,

        -- Worker Fields
        -- Fields related to the information about the worker profile of the contract.
        aca.worker_name as contractor_name,
        aca.worker_email as contractor_email,
        aca.worker_country as contractor_country,
        aca.worker_date_of_birth,
        aca.worker_nationality,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        aca.client_name,
        aca.client_email,
        aca.client_country,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        aca.company_name,
        aca.hiring_country,
        aca.organization_country_code,
        aca.company_size_segment,
        aca.company_segment,
        aca.industry,
        aca.org_first_payment_date as first_payment_date,
        aca.deel_hr_access_status_changed_at,

        -- Salesforce fields
        -- Fields that are coming from salesforce and related to the contract.
        aca.account_owner_id,
        aca.account_id,
        aca.account_name,
        aca.account_owner_name,
        aca.account_csm_segment,
        aca.csm_name,
        aca.csm_email,
        aca.cs_customer_tier,
        aca.account_owner_manager_name

    from
        {{ ref('int_all_contracts_activity') }} as aca
        left join addons_aggregated as addons
            on
                aca.contract_id = addons.contract_id
                and aca.date = addons.reporting_date
    where
        aca.contract_id > 0
)

select *
from final
