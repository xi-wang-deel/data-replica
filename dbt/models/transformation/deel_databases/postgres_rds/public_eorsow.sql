{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    EORContractId as eor_contract_id,
    createdAt as created_at,
    updatedAt as updated_at,
    status,
    sentToClientAt as sent_to_client_at,
    sentToEmployeeAt as sent_to_employee_at,
    eorClientSignedAt as eor_client_signed_at,
    eorEmployeeSignedAt as eor_employee_signed_at
    clientSignedAt as client_signed_at,
    employeeSignedAt as employee_signed_at,
    effectiveDate as effective_date,
    startDate as start_date,
    lateStart as late_start_date,
    endDate as end_date,
    jobTitle as job_title,
    employeeLegalName as employee_legal_name,
    employeeEmail as employee_email,
    employeeAddress as employee_address,
    employeeNationality as employee_nationality,
    employeePersonalId as employee_personal_id,
    employmentType as employment_type,
    employeeQualification as employee_qualification,
    scope,
    salary,
    employerCost as employer_cost,
    managementFee as management_fee,
    managementFeeUSD as management_fee_usd,
    healthBenefit as health_benefit,
    variable as variable,
    organizationType as organisation_type,
    holidaysType as holidays_type,
    probationPeriodType as probation_period_type
    -- amendedItems as amended_items,
    -- initial as is_initial,
    -- data,
    -- eorClientSignature as eor_client_signature,
    -- eorEmployeeSignature as eor_employee_signature,
    -- employeeSignature as employee_signature,
    -- clientSignature as client_signature,
    -- EmployeeTemplateId as employee_template_id,
    -- ClientTemplateId as client_template_id,
    -- voidItems as void_items
from {{ source('postgres_rds_public', 'eorsow') }}
where deletedAt is null
