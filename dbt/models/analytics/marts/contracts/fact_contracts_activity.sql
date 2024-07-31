-- fact_contracts_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'contracts',
    tags = ['daily']
) }}

with final as (
    select
        -- Grouping is made according to context except Ids.
        -- Please follow this grouping when adding fields.

        -- Date ranges
        aca.unique_key,
        aca.date,
        aca.is_month_last_day_or_now,
        aca.is_end_of_quarter_or_now,

        -- IDs
        aca.contract_id,
        aca.contract_oid,
        aca.client_profile_id,
        aca.contractor_profile_id,
        aca.organization_id,
        aca.hris_profile_id,
        aca.team_id,
        aca.last_organization_id as client_last_organization_id,
        aca.eor_id,

        -- Contract Core Info
        -- This group collects info mainly from the source contract table and for mainly fields that are common to all contract types.
        -- These fields are related to the contract itself
        aca.contract_type,
        aca.contract_type_main,
        aca.contract_type_group,
        aca.status as contract_status,
        aca.admin_dash_link,
        aca.job_title_name,
        aca.contract_job_title as job_title,
        aca.job_title_group,
        aca.country,
        aca.state,
        aca.compensation_currency as currency,
        aca.is_effective,

        -- Contract Main Milestones
        -- This group is for main milestone points of a contract within its whole lifecycle.
        aca.is_new as is_new_contract,
        aca.start_date,
        aca.actual_end_date,
        aca.activated_at,
        aca.deactivated_at,

        -- Contract IC specific info
        -- Fields related to the contract itself and specific to IC contracts
        aca.is_contract_payable_current_month,
        aca.is_abandoned_ic_contract,
        aca.ic_has_misclassification_signal as has_misclassification_signal,
        aca.ic_is_paid_outside_of_deel as is_paid_outside_of_deel,
        aca.count_total_invoices_paid_at_per_worker,

        -- Contract EOR specific info
        -- Fields related to the contract itself and specific to EOR contracts
        aca.eor_name,
        aca.eor_legal_name,
        aca.eor_has_work_visa,
        aca.eor_type,
        aca.eor_termination_type,
        aca.employment_country,
        aca.employment_state,
        aca.is_payroll_active,
        aca.is_internal as eor_is_internal,

        -- Addon/Feature
        aca.is_shielded,
        aca.ic_is_premium_active,
        aca.has_mobility_management_fee_subscription,
        aca.has_background_check,
        aca.is_background_check_eligible,
        aca.ic_is_eligible_for_advance,
        iff(addons.contract_id is not null and addons.product_type = 'nda', true, false) as has_nda_active,
        iff(addons.contract_id is not null and addons.product_type = 'dpa', true, false) as has_dpa_active,
        iff(addons.contract_id is not null and addons.product_type = 'hofy', true, false) as has_hofy_active,
        iff(addons.contract_id is not null and addons.product_type = 'travel_insurance', true, false) as has_travel_insurance_active,
        iff(addons.contract_id is not null and addons.product_type = 'we_work', true, false) as has_wework_active,
        iff(addons.contract_id is not null and addons.product_type = 'provided_equipment', true, false) as has_provided_equipment_active,

        -- Employment Terms
        -- Fields related to compensation data of the contract.
        aca.compensation_scale,
        aca.annualized_compensation_estimated_usd,
        aca.is_hourly_compensation,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have.
        aca.payment_cycle_scale,
        aca.payment_cycle_status,
        aca.latest_hourly_report_reported_at,
        aca.first_payment_at,
        aca.last_payment_at,
        aca.next_payment_due_at,

        -- Worker Fields
        -- Fields related to the information about the worker profile of the contract.
        aca.worker_name as contractor_name,
        aca.worker_email as contractor_email,
        aca.worker_country as contractor_country,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        aca.client_name,
        aca.client_email,
        aca.client_country,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        aca.company_name,
        aca.hiring_country,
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
        left join {{ ref('int_contract_addon_daily') }} as addons
            on
                aca.contract_id = addons.contract_id
                and aca.date = addons.reporting_date
    where
        aca.contract_id > 0
        and aca.is_active = true
)

select *
from final
