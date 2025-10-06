-- int_employee_contract_additional_info

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with spain_medical_check as (

    select
        c.contract_id,
        idpv.value = 'yes' as has_opted_in_spain_medical_check
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ ref('stg_deel_employee_data_management__instances') }} as edmi
            on c.contract_id = edmi.external_entity_id
        inner join {{ ref('stg_deel_employee_data_management__instance_data_point_values') }} as idpv
            on edmi.instance_id = idpv.instance_id
        inner join {{ ref('stg_deel_employee_data_management__data_points') }} as dp
            on idpv.data_point_id = dp.data_point_id
    where
        edmi.template_id = 'eb6e192c-f395-4aad-95a7-94f65bd3c842'
        and dp.alias = 'deel_compliance-docs_es_spain-medical-check-yes-no'
    qualify row_number() over (partition by c.contract_id order by idpv.value desc) = 1

),

final as (
    select
        c.contract_id as employee_contract_id,
        c.contract_type,
        c.data['additionalInfo']['dob']::varchar as dob,
        c.data['additionalInfo']['maritalStatus']::varchar as marital_status,
        c.data['additionalInfo']['gender']::varchar as gender,
        c.data['additionalInfo']['lastName']::varchar as last_name,
        c.data['additionalInfo']['firstName']::varchar as first_name,
        c.data['additionalInfo']['emergencyContactEmail']::varchar as emergency_contact_email,
        c.data['additionalInfo']['emergencyContactMobile']::varchar as emergency_contact_mobile,
        c.data['additionalInfo']['idType']::varchar as id_type,
        c.data['additionalInfo']['emergencyContactName']::varchar as emergency_contact_name,
        c.data['additionalInfo']['emergencyContactRelationship']::varchar as emergency_contact_relationship,
        c.data['additionalInfo']['additionalName']::varchar as additional_name,
        c.data['additionalInfo']['middleName']::varchar as middle_name,
        c.data['additionalInfo']['passportIssueDate']::varchar as passport_issue_date,
        c.data['additionalInfo']['passportNumber']::varchar as passport_number,
        c.data['additionalInfo']['passportIssuePlace']::varchar as passport_issue_place,
        c.data['additionalInfo']['passportValidateDate']::varchar as passport_validate_date,
        c.data['additionalInfo']['idNumber']::varchar as id_number,
        c.data['additionalInfo']['idIssuePlace']::varchar as id_issue_place,
        c.data['additionalInfo']['idValidateDate']::varchar as id_validate_date,
        c.data['additionalInfo']['idIssueDate']::varchar as id_issue_date,
        coalesce(
            c.data['additionalInfo']['socialSecurityNumber']::varchar,
            c.data['additionalInfo']['socialSecurity']::varchar,
            c.data['additionalInfo']['socialInsuranceNumber']::varchar,
            c.data['additionalInfo']['socicalSecurityIdNumber']::varchar,
            c.data['additionalInfo']['socialInsurance']::varchar,
            c.data['additionalInfo']['insuranceNumber']::varchar,
            iff(
                empc.employment_country = 'DK',
                replace(c.data['additionalInfo']['cprSocialSecurityNumber']::varchar, '-', ''),
                c.data['additionalInfo']['cprSocialSecurityNumber']::varchar
            ),
            c.data['additionalInfo']['nationalInsuranceNumber']::varchar,
            c.data['additionalInfo']['inszNumber']::varchar
        ) as social_security,
        social_security as social_insurance, -- to be deleted in the future, logic moved to social_security
        social_security as national_insurance_number, -- to be deleted in the future, logic moved to social_security
        social_security as insurance_number, -- to be deleted in the future, logic moved to social_security
        iff(
            empc.employment_country = 'DK', -- to be deleted in the future, logic moved to social_security
            replace(c.data['additionalInfo']['cprSocialSecurityNumber']::varchar, '-', ''),
            c.data['additionalInfo']['cprSocialSecurityNumber']::varchar
        ) as cpr_social_security_number,
        c.data['additionalInfo']['taxId']::varchar as tax_id,
        c.data['additionalInfo']['occupation']::varchar as occupation,
        c.data['additionalInfo']['deductions']::varchar as deductions,
        c.data['additionalInfo']['signatureText']::varchar as signature_text,
        c.data['additionalInfo']['signatureDate']::varchar as signature_date,
        c.data['additionalInfo']['NIF']::varchar as nif,
        c.data['additionalInfo']['placeOfBirth']::varchar as place_of_birth,
        c.data['additionalInfo']['levelOfEducation']::varchar as level_of_education,
        c.data['additionalInfo']['age']::varchar as age,
        c.data['additionalInfo']['id']::varchar as id,
        c.data['additionalInfo']['RFC']::varchar as rfc,
        c.data['additionalInfo']['CURP']::varchar as curp,
        c.data['additionalInfo']['motherName']::varchar as mother_name,
        c.data['additionalInfo']['motherLastName']::varchar as mother_last_name,
        c.data['additionalInfo']['fatherName']::varchar as father_name,
        c.data['additionalInfo']['capitalFormingBenefitsExists']::varchar as capital_forming_benefits_exists,
        c.data['additionalInfo']['denomination']::varchar as denomination,
        c.data['additionalInfo']['taxClass']::varchar as tax_class,
        c.data['additionalInfo']['stateInsurer']::varchar as state_insurer,
        c.data['additionalInfo']['relationshipTiers']::varchar as relationship_tiers,
        c.data['additionalInfo']['employeeTier']::varchar as employee_tier,
        c.data['additionalInfo']['levelOfTraining']::varchar as level_of_training,
        c.data['additionalInfo']['vwlBIC']::varchar as vwl_bic,
        c.data['additionalInfo']['vwlAmount']::varchar as vwl_amount,
        c.data['additionalInfo']['vwlRecipient']::varchar as vwl_recipient,
        c.data['additionalInfo']['vwlContractNumber']::varchar as vwl_contractnumber,
        c.data['additionalInfo']['vwlSince']::varchar as vwl_since,
        c.data['additionalInfo']['vwlIBAN']::varchar as vwl_iban,
        c.data['additionalInfo']['numberOfChildrenExemptions']::varchar as number_of_children_exemptions,
        c.data['additionalInfo']['ssin']::varchar as ssin,
        c.data['additionalInfo']['phoneNumber']::varchar as phone_number,
        c.data['additionalInfo']['childTaxAllowances']::varchar as child_tax_allowances,
        c.data['additionalInfo']['citizenCardNumber']::varchar as citizen_card_number,
        c.data['additionalInfo']['citizenCardValidationDate']::varchar as citizen_card_validation_date,
        coalesce(c.data['additionalInfo']['taxpayerNumber']::varchar, c.data['additionalInfo']['taxNumber']::varchar) as tax_payer_number,
        c.data['additionalInfo']['CPF']::varchar as cpf_number,
        c.data['additionalInfo']['obtainRulingSubject']::varchar as obtain_30pct_ruling_subject,
        c.data['additionalInfo']['panCardNumber']::varchar as pan_card_number,
        c.data['additionalInfo']['adharCardNumber']::varchar as adhar_card_number,
        c.data['additionalInfo']['UANNumber']::varchar as uan_number,
        c.data['additionalInfo']['mainOrSecondTaxation']::varchar as main_or_second_taxation,
        c.data['additionalInfo']['PESEL']::varchar as pesel_number,
        c.data['additionalInfo']['resumeDegree']::varchar as resume_degree,
        c.data['additionalInfo']['educationArea']::varchar as education_area,
        c.data['additionalInfo']['householdConstitution']::varchar as household_constitution,
        c.data['additionalInfo']['numberOFChildren']::varchar as number_of_children,
        c.data['additionalInfo']['fullEmployeeName']::varchar as full_employee_name,
        c.data['additionalInfo']['f_EmployeeFullLegalName']::varchar as employee_full_legal_name,
        c.data['additionalInfo']['EEAddress']::varchar as employee_address,
        c.data['additionalInfo']['ahvNumber']::varchar as ahv_number,
        c.data['additionalInfo']['yearsInSamePosition']::varchar as years_in_same_position,
        c.data['additionalInfo']['BSN']::varchar as bsn,
        nullif(c.data['additionalInfo']['caSINexpiryDate']::varchar, '') as ca_sin_expiry_date,
        c.data['additionalInfo']['medicalDisabiltiy']::varchar as has_medical_disability,
        smc.has_opted_in_spain_medical_check,
        c.data['additionalInfo']['haveInsurance']::varchar as has_health_insurance_provider,
        c.data['additionalInfo']['codemNumber']::varchar as codem_number,
        c.data['additionalInfo']['bankAccountApplication']::varchar as salary_account_in_uruguay_status,
        c.data['additionalInfo']['PPSN']::varchar as ppsn,
        c.data['additionalInfo']['f_FiscalResidencyMovedOn']::varchar as fiscal_residency_moved_on,
        c.data['additionalInfo']['f_EligibleForImpatsTaxApplication']::varchar as is_eligible_for_impats_tax_application,
        c.data['additionalInfo']['ifEligibleForImpatsTaxApplicationStartYear']::varchar as impats_tax_application_start_year,
        c.data['additionalInfo']['ifEligibleForImpatsTaxApplicationEndYear']::varchar as impats_tax_application_end_year,
        nullif(c.data['additionalInfo']['npsCorporateContributionTier2Ccd2']::varchar, '') as nps_ccd2,
        c.data['additionalInfo']['doYouWishToTransferYourCurrentBavToDeel']::boolean as is_bav_transfer_requested,
        coalesce(c.data['taxInfoAutoApproved']::boolean, false) as is_tax_info_auto_approved,
        c.data['additionalInfo']['ESIRPFRate']::varchar as irpf_spain,
        tax.eor_contract_id is not null as has_tax_relief_questionnaire,
        tax.status as tax_relief_status,
        tax.tax_percentage as tax_relief_tax_percentage,
        c.data['additionalInfo']['f_FirstNameKatakana']::varchar as first_name_katakana,
        c.data['additionalInfo']['f_LastNameKatakana']::varchar as last_name_katakana,
        c.data['additionalInfo']['f_MiddleNameKatakana']::varchar as middle_name_katakana
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__eor_contracts') }} as empc
            on c.contract_id = empc.employee_contract_id
        left join spain_medical_check as smc
            on c.contract_id = smc.contract_id
        left join {{ ref('stg_deel_eor_experience__eor_contract_copyright_tax_reliefs') }} as tax
            on empc.eor_contract_id = tax.eor_contract_id
    where
        c.contract_type in ('employee', 'global_payroll', 'hris_direct_employee')
)

select *
from final
