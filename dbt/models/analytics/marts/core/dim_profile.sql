-- dim_profile

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with unsubscribe_info as (
    select distinct email
    from {{ ref('unsubscribe_list') }}
),

final as (
    select
        i.profile_id,
        i.profile_uuid,
        i.user_id,
        i.team_id,
        i.current_legal_entity_id,
        i.profile_type,
        i.profile_category,
        i.is_employee,
        i.created_at,
        i.email,
        i.domain,
        i.domain_type,
        i.name,
        i.country,
        i.kyc,
        i.is_demo_profile,
        i.job_title,
        i.is_compliance_review_confirmed,
        i.first_time_invoice_review_status,
        i.has_accepted_get_hired_program,
        i.last_organization_id,
        i.timezone,
        i.first_name,
        i.middle_name,
        i.last_name,
        i.first_name_english_characters,
        i.last_name_english_characters,
        i.username,
        i.birth_date,
        i.age,
        i.age_bracket,
        i.age_bracket_year,
        i.citizen_country,
        i.residential_country,
        i.tax_residence_country,
        i.invoicing_country,
        i.residential_province,
        i.city,
        i.street,
        i.zip,
        i.phone_number,
        i.legal_company_name,
        i.company_country,
        i.company_province,
        i.company_city,
        i.company_zip,
        i.company_street,
        i.company_timezone,
        i.company_type,
        i.company_tax_id,
        i.company_personal_citizen,
        i.company_personal_id_type,
        i.company_personal_id,
        i.is_auto_withdraw_enabled,
        i.is_expense_card_enabled,
        i.is_deel_employee, -- DO NOT bring this field to Looker (Elijah)
        i.earned_wage_access_status,
        i.poc_type,
        i.poc_notes,
        i.poc_level,
        i.poc_products_list,

        -- Clients
        i.last_saas_revenue_date,
        i.is_churn,
        i.last_paid_invoice,
        i.last_sf_contact_id,
        i.team_status,
        i.org_status,
        i.team_role_latest,
        i.org_role_latest,
        i.last_login,
        i.is_opportunity_with_that_domain,
        i.is_first_profile_with_domain,
        i.is_self_signup,
        i.days_from_dispute_to_cdd1_approval,
        i.count_ic_mass_work_uploads,
        i.count_ic_mass_work_uploads_with_errors,
        i.cdd1_approval_date,
        i.first_client_invoice_at,
        i.last_email_login_at,
        i.email_onboarded_at, -- for clients and contractors
        i.onboarding_status,

        -- Contractors
        i.card_user_id,
        i.is_deel_card_user,
        i.got_deel_card_at,
        i.has_active_deel_card,
        i.is_active_deel_card_user,
        i.total_advances,
        i.advance_user_type,
        i.preferred_withdrawal_method,
        i.preferred_withdrawal_currency,
        i.total_contractor_uploaded_files,
        i.user_source_type,
        iff(ui.email is not null, true, false) as is_unsubscribed,
        i.is_contractor_blocked,
        i.last_contractor_invoice_paid_at,
        i.profile_blocked_at,
        i.archived_at,
        i.employee_has_contractor_profile,
        i.is_deel_community_user,
        i.is_deel_hr_enabled,
        i.is_global_payroll_enabled,
        i.is_eligible_for_advance,
        i.profile_current_admin_tags
    from
        {{ ref('int_profile') }} as i
        left join unsubscribe_info as ui
            on i.email = ui.email
)

select *
from final
