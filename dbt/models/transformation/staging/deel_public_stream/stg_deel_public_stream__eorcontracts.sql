-- stg_deel_public_stream__eorcontracts

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as eorcontract_id,

        -- IDs
        employeecontractid,
        is_auto_quote_validation_passed,
        healthplanid,
        ea_reviewed_by_profile_id,
        employeeid,
        ea_template_instance_id,
        eorid,
        contractid,
        resignationlettertemplateid,
        icp_id,
        state_data_version_id,
        refundmethodid,
        active_termination_id,
        addressid,
        country_data_version_id,
        verification_letter_jira_ticket_id,
        special_job_id,

        -- Strings
        signing_bonus_payout_type,
        quote,
        resignationlettersignature,
        cancellation_message,
        active_termination_status,
        work_arrangement_description,
        work_schedule_assignment_settings,
        cancellation_reason,
        reject_reason,
        endingtype,
        signatory_position_ea,
        employmentstate,
        endingapprovalstatus,
        origin,
        icp_status,
        refund_client_balance_currency,
        ea_request_changes_reason,
        work_arrangement,
        employmentcountry,
        signatory_position_sow,
        resignationletterattachment,
        "_meta/op" as meta_op,
        reason_for_fixed_term,
        deposit_skipped_reason,

        -- Numerics
        country_data_deel_engine_version,
        firstmonthsalary,
        registered_by,
        foreign_currency_contract_fee_usd,
        healthallowance_old,
        signingbonus,
        depositmonths,
        standardmonthlyclientcontribution,
        firstmonthemployercost,
        offboarded_by,

        -- Booleans
        refund_using_client_balance,
        is_foreign_currency_contract,
        skip_severance_deposit,
        hassingingbonusinvoice,
        is_after_13th_14th_salary_feature,
        completedonboarding,
        ea_review_enabled,
        offboarded_by_icp,
        is_employee_onboarding_delayed,
        is_ea_countersign_allowed_without_deposit,
        employee_past_probation,
        payrolleligible,
        isonboardingonhold,
        is_resubmit_enabled,
        is_early_invoice_enabled,
        is_verification_letter_sharing_enabled,
        is_consultant_contract,
        was_migrated_to_gp,
        registered_by_icp,
        workvisa,
        allow_consultant_equipment_reimbursement,

        -- Dates
        employeeagreementsentat,
        expected_registration_date,

        -- Timestamps

        -- Semi-structured data
        endingadditionalinfo,
        signfees,
        deel_engine_country_data_versions,
        deposit_months_rules,
        data,

        -- Other
        refunded_off_platform_at,
        quotestartdate,
        startdate,
        exclusivityend,
        endingapprovedat,
        enddateconfirmedat,
        createdat,
        resubmitted_at,
        quoterespondedat,
        registered_by_icp_at,
        endingdocumentsconfirmedat,
        updatedat,
        migrated_at,
        resignationlettersignedat,
        seniority_date,
        ea_client_reviewed_at,
        quoterequestedat,
        endingfinalpaymentconfirmedat,
        offboarded_by_icp_at,
        flow_published_at

    from {{ source('deel_public_stream', 'eorcontracts_live') }}
    where "_meta/op" != 'd'
)

select *
from final
