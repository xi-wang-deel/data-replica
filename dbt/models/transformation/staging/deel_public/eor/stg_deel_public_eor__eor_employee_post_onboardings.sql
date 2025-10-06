-- stg_deel_public_eor__eor_employee_post_onboardings

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}

select

    -- IDs
    id as post_onboarding_id,
    eor_contract_id,

    -- Strings
    state_machine_instance['historyValue']['states']['Tasks']['current']['SOCIAL_SECURITY_ENROLLMENT']::text as social_security_enrollment_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['MEDICAL_CHECK']::text as medical_check_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['MANDATORY_TRAININGS']::text as mandatory_trainings_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['HEALTH_BENEFITS']::text as health_benefit_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['PENSION_BENEFITS']::text as pension_benefit_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['E_VERIFY']::text as e_verify_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['I9']::text as i9_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['PIT_REGISTRATION']::text as pit_registration_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['30_TAX_RULING']::text as tax_ruling_30_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['BANKING_DETAILS_CHECK']::text as bank_details_check_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['JD_TRANSLATION']::text as jd_translation__status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['EA_CATEGORY']::text as ea_category_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['MOM_PEP_NOTIFICATION']::text as mom_pep_notification_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['T2_CARD_REGISTRATION']::text as t2_card_registration_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['COR_CODE']::text as cor_code_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['VISA_APPLICATION']::text as visa_application_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['EDUCATION_LEVEL_AND_TITLE']::text as education_level_and_title_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['SERVICE_BOOK_ENROLLMENT']::text as service_book_enrollment_status,
    state_machine_instance['historyValue']['states']['Tasks']['current']['EDF_FORM']::text as edf_form_status,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at

from {{ source('deel_public_stream','eor_employee_post_onboardings') }}
where "_meta/op" != 'd'
