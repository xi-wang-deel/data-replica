-- fact_contracts

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    enabled = false,
    tags = ['hourly', 'postgres_rds_dimensions', 'transform'],
) }}

with last_status_change as (
    select
        contract_id,
        max(status_updated_at) as last_status_updated_at
    from {{ ref('int_contract_statuses_history') }}
    group by 1
),

-- Note: There is no need to have an aditional CTE if there are no aggregations
start_date_buffer as (
    select
        country_code,
        start_date_buffer
    from {{ ref('dim_eor_country_data') }}
    where start_date_buffer is not null
    qualify row_number() over (partition by country_code order by start_date_buffer desc) = 1
),

final as (
    select
        -- IDs
        contracts.contract_id,
        contracts.contract_oid,
        contracts.client_profile_id,
        contracts.contractor_profile_id,
        contracts.creator_profile_id,
        contracts.hris_profile_id,
        contracts.employee_profile_id,
        contracts.organization_id,
        contracts.client_legal_entity_id,
        contracts.team_id,
        contracts.eor_team_id,
        contracts.owner_id,
        contracts.job_title_id,
        contracts.seniority_id,
        contracts.template_id,
        contracts.custom_template_id,
        contracts.shield_msa_contract_id,
        contracts.national_register_number,

        -- Strings
        contracts.admin_dash_link,
        contracts.name,
        contracts.employee_or_contractor_name, -- For EOR type take this info from employee contract
        contracts.job_title_name,
        contracts.seniority_name,
        contracts.contract_type_main,
        contracts.contract_type_group,
        contracts.contract_type,
        contracts.status,
        contracts.people_list_status,
        contracts.currency,
        contracts.state,
        contracts.country,
        contracts.timezone,
        contracts.who_reports,
        contracts.invited_client_email,
        contracts.invited_contractor_email,
        contracts.invited_employee_or_contractor_email,
        contracts.note,
        contracts.description,
        contracts.special_clause,
        contracts.pdf,
        contracts.attachment,
        contracts.current_tags,
        contracts.client_signature,
        contracts.contractor_signature,
        contracts.confidence,
        contracts.i9_sections_1_status,
        contracts.i9_sections_2_status,
        contracts.new_or_renewal_payment,
        contracts.payment_cycle_scale,
        contracts.payment_cycle_status,
        contracts.days_to_start_bucket,
        contracts.termination_notice_days_group,
        contracts.created_date_category,
        contracts.contract_po_number,


        -- Numbers
        contracts.seniority_level,
        contracts.time_to_countersign,
        contracts.days_to_start,
        contracts.termination_notice_days,
        contracts.withholding_tax_percentage,
        contracts.approves,
        contracts.rate,
        contracts.month_scaling,
        contracts.salary_histogram_bucket,


        -- Booleans
        contracts.is_active_now, -- this includes internal eors as well
        contracts.is_main_income,
        contracts.is_contractor_invited,
        contracts.is_shielded,
        contracts.is_premium,
        contracts.is_latest_contract_for_contractor,
        contracts.may_have_equity,
        contracts.has_work_visa,
        contracts.has_mobility_management_fee_subscription,
        contracts.has_benefits,
        contracts.was_in_mass_upload,
        contracts.has_background_check,
        contracts.has_pending_ws,
        contracts.is_eligible_for_advance,
        contracts.has_work_submitted_payg,
        contracts.is_salary_insight_match,
        contracts.is_w9_tax_form_required,
        contracts.has_w9_tax_form_uploaded,
        contracts.has_start_date_on_creation,
        contracts.has_end_date_on_creation,
        contracts.is_only_missing_country,
        contracts.is_only_missing_seniority,
        contracts.is_only_missing_jobtitle,
        contracts.country_specific_check_items_done,
        iff(cpm.contract_id is not null, true, false) as is_contract_payable_current_month,
        contracts.has_misclassification_signal,

        -- Dates
        contracts.contractor_signed_at_updated_date,
        contracts.signed_completion_date,
        contracts.initial_effective_date,
        contracts.effective_date,
        start_date_buffer.start_date_buffer as eor_start_date_buffer,
        contracts.gp_start_date,
        contracts.completion_date,
        contracts.eor_expected_pay_date,
        contracts.ic_paid_work_last_complete_month,

        -- Timestamps
        contracts.contractor_invited_at,
        contracts.client_invited_at,
        contracts.first_sign,
        contracts.contractor_signed_at,
        contracts.client_signed_at,
        contracts.additional_information_reviewed_at,
        contracts.activated_at,
        contracts.deactivated_at,
        contracts.completed_at,
        contracts.created_at,
        contracts.updated_at,
        last_stat_change.last_status_updated_at,
        contracts.first_payment_at,
        contracts.last_payment_at,
        contracts.next_payment_due_at,
        contracts.latest_misclassification_signal_created_at
    from
        {{ ref('int_contracts') }} as contracts
        left join last_status_change as last_stat_change
            on contracts.contract_id = last_stat_change.contract_id
        left join start_date_buffer as start_date_buffer
            on
                contracts.country = start_date_buffer.country_code
                and contracts.contract_type in ('eor', 'employee')
        left join {{ ref('int_contract_payable_monthly') }} as cpm
            on
                contracts.contract_id = cpm.contract_id
                and date_trunc('month', current_date) = cpm.reporting_month
)

select *
from final
