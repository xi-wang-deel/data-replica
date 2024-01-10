-- int_eor_employee_post_onboarding_tasks.sql
{{ config(
    materialized = 'table',
    unique_key = 'eor_sow_id',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}

with eor_onboarding_tasks as (
    select
        eor_contract_id,
        updated_at,
        social_security_enrollment_status as social_security_enrollment,
        medical_check_status as medical_check,
        mandatory_trainings_status as mandatory_trainings,
        health_benefit_status as health_benefit,
        pension_benefit_status as pension_benefit,
        e_verify_status as e_verify,
        i9_status as i9,
        pit_registration_status as pit_registration,
        tax_ruling_30_status as tax_ruling_30,
        bank_details_check_status as bank_details_check,
        jd_translation__status as jd_translation,
        ea_category_status as ea_category,
        mom_pep_notification_status as mom_pep_notification,
        t2_card_registration_status as t2_card_registration,
        cor_code_status as cor_code,
        visa_application_status as visa_application,
        education_level_and_title_status as education_level_and_title,
        service_book_enrollment_status as service_book_enrollment,
        edf_form_status as edf_form
    from
        {{ ref('stg_deel_public_eor__eor_employee_post_onboardings') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['eor_contract_id', 'task_name']) }} as unique_key,
        eor_contract_id,
        updated_at,
        task_name,
        task_status

    from eor_onboarding_tasks
        unpivot (
            task_status for task_name in
            (
                social_security_enrollment,
                medical_check,
                mandatory_trainings,
                health_benefit,
                pension_benefit,
                e_verify,
                i9,
                pit_registration,
                tax_ruling_30,
                bank_details_check,
                jd_translation,
                ea_category,
                mom_pep_notification,
                t2_card_registration,
                cor_code,
                visa_application,
                education_level_and_title,
                service_book_enrollment,
                edf_form
            )
        )
)

select *
from final
