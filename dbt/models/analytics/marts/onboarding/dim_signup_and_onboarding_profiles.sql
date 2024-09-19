-- dim_signup_and_onboarding_profiles

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    unique_key = ['profile_id'],
    tags = ["hourly", "product"]
) }}

{% set signup_and_onboarding_steps = dbt_utils.get_column_values(
    table=ref('stg_deel_public__profile_events'),
    where="type = 'onboarding.step_completed'",
    column='payload:current::varchar',
    default=['None']
) %}

with zendesk_tickets as (
    select
        zendesk_support_tickets.ticket_id,
        zendesk_support_tickets.created_at as ticket_created_at,
        profiles.profile_id
    from {{ ref('zendesk_support_deel__tickets') }} as zendesk_support_tickets
        inner join {{ ref('int_zendesk_support_deel__users') }} as zendesk_support_users
            on zendesk_support_tickets.requester_id = zendesk_support_users.user_id
        inner join {{ ref('stg_deel_public__profile') }} as profiles
            on zendesk_support_users.email = profiles.email
    where lower(zendesk_support_tickets.root_cause_team) = 'onboarding'
    -- getting earliest ticket for each profile
    qualify row_number() over (partition by profiles.profile_id order by zendesk_support_tickets.created_at asc) = 1
),

product_reviews as (
    select *
    from {{ ref("stg_deel_public__product_reviews") }}
    where product = 'onboarding'
    -- getting earliest review for each profile
    qualify row_number() over (partition by profile_id order by created_at asc) = 1
),

final as (
    select
        pivoted.profile_id,
        pivoted.add_bank_details,
        pivoted.additional_details,
        pivoted.bank_details,
        pivoted.company_address_updated,
        pivoted.company_created,
        pivoted.compliance_docs,
        pivoted.configure_your_organization,
        pivoted.create_a_contract,
        pivoted.create_employee_account,
        pivoted.create_time_off_policy,
        pivoted.onboarding_minutes_start_to_finish,
        pivoted.signup_minutes_start_to_finish,
        pivoted.first_legal_entity_address_updated,
        pivoted.first_legal_entity_created,
        pivoted.first_team_created,
        pivoted.onboarding_completed,
        pivoted.payroll_additional_info,
        pivoted.payroll_and_compliance_info,
        pivoted.personal_address_updated,
        pivoted.personal_details_completed,
        pivoted.personal_general_updated,
        pivoted.profile_completed,
        pivoted.profile_type_chosen,
        pivoted.provide_your_company_details,
        pivoted.set_a_withdrawal_method,
        pivoted.set_up_a_payment_method,
        pivoted.sexual_harassment_training,
        pivoted.sign_your_agreement,
        pivoted.sign_your_contract,
        pivoted.submit_additional_details,
        pivoted.sync_employee_and_job_information,
        pivoted.upload_compliance_documents,
        pivoted.user_registered,
        pivoted.user_verified,
        pivoted.verify_your_identity,
        pivoted.verify_your_shareholders,
        pivoted.visa_assessment_information,
        pivoted.visa_assessment_information_additional_questions,
        pivoted.profile_type,
        pivoted.current_step,
        pivoted.current_step_completed_at,
        pivoted.created_at,
        invoices.first_invoice_paid_at,
        contracts.effective_date::timestamp_ntz as first_contract_effective_date,
        contracts.client_signed_at as first_contract_client_signed_at,
        contracts.contractor_signed_at as first_contract_contractor_signed_at,
        contracts.contract_created_at as first_contract_created_at,
        contracts.updated_at as first_contract_updated_at,
        contracts.status as first_contract_status,
        product_reviews.review_id as onboarding_csat_review_id,
        iff(pivoted.profile_completed is not null, true, false) as is_signup_completed,
        iff(pivoted.onboarding_completed is not null, true, false) as is_onboarding_completed,
        case when pivoted.profile_type = 'client' then invoices.first_invoice_paid_at end as client_first_paid_invoice_at,
        case when pivoted.profile_type = 'contractor' then invoices.first_invoice_paid_at end as contractor_first_paid_invoice_at,
        case when pivoted.profile_type = 'eor' then invoices.first_invoice_paid_at end as eor_first_paid_invoice_at,
        iff(coalesce(client_first_paid_invoice_at, contractor_first_paid_invoice_at, eor_first_paid_invoice_at) is not null, true, false)
            as is_activation_completed,
        iff(
            zendesk_tickets.ticket_created_at >= pivoted.created_at and zendesk_tickets.ticket_created_at <= invoices.first_invoice_paid_at,
            true,
            false
        )
            as is_zd_ticket_activated_in_30_days,
        -- this for loop compares the value of every other step to the value of the profile_completed step to see if any steps were completed after the profile_completed step
        case
            when
            {% for step in signup_and_onboarding_steps %}
                {% if not loop.first %}or {% endif %}
                    pivoted.{{ step }} > pivoted.profile_completed
            {% endfor %}
                then true
            else false
        end as completed_signup_but_no_onboarding_started,
        -- setting negative time differences to null as they are not valid for these columns
        case
            when is_signup_completed = 'true' and datediff(minute, pivoted.current_step_completed_at, contracts.contractor_signed_at) > 0
                then
                    datediff(minute, pivoted.current_step_completed_at, contracts.contractor_signed_at)
        end as minutes_from_sign_up_end_to_contractor_signed,
        case
            when datediff(minute, pivoted.created_at, invoices.first_invoice_paid_at) > 0
                then
                    datediff(minute, pivoted.created_at, invoices.first_invoice_paid_at)
        end as minutes_from_sign_up_start_to_first_invoice,
        case
            when is_signup_completed = 'true' and datediff(minute, pivoted.current_step_completed_at, invoices.first_invoice_paid_at) > 0
                then
                    datediff(minute, pivoted.current_step_completed_at, invoices.first_invoice_paid_at)
        end as minutes_from_sign_up_end_to_first_invoice,
        coalesce(datediff(minute, invoices.first_invoice_paid_at, pivoted.onboarding_completed) <= 43200, false)
            as is_activated_30_days_after_onboarding,
        coalesce(datediff(minute, invoices.first_invoice_paid_at, pivoted.onboarding_completed) <= 86400, false)
            as is_activated_60_days_after_onboarding
    from {{ ref("int_signup_and_onboarding_pivoted") }} as pivoted
        left join {{ ref("int_signup_and_onboarding_invoices") }} as invoices
            on pivoted.profile_id = invoices.profile_id
        left join {{ ref("int_signup_and_onboarding_contracts") }} as contracts
            on pivoted.profile_id = contracts.profile_id
        left join product_reviews
            on pivoted.profile_id = product_reviews.profile_id
        left join zendesk_tickets
            on pivoted.profile_id = zendesk_tickets.profile_id
)

select * from final
