{% snapshot eor_sow_snapshot %} -- should this be eor?

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_sow_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as eor_sow_id,
    eorcontractid as eor_contract_id,
    employeetemplateid as employee_template_id,
    clienttemplateid as client_template_id,
    employeepersonalid as employee_personal_id,
    startdate as start_date,
    latestart as late_start_date,
    eorclientsignedat as eor_client_signed_at,
    eoremployeesignedat as eor_employee_signed_at,
    clientsignedat as client_signed_at,
    employeesignedat as employee_signed_at,
    jobtitle as job_title,
    employeelegalname as employee_legal_name,
    employeeemail as employee_email,
    employeeaddress as employee_address,
    employeenationality as employee_natio_nality,
    lower(replace(employmentType, '-', ' ')) as employment_type,
    effectivedate as effective_date,
    employercost as employer_cost,
    managementfee as management_fee,
    healthbenefit as health_benefit,
    variable,
    organizationtype as organization_type,
    holidaystype as holidays_type,
    probationperiodtype as probation_period_type,
    scope,
    enddate as end_date,
    managementfeeusd as management_fee_usd,
    amendeditems as amended_items,
    salary,
    senttoclientat as sent_to_client_at,
    senttoemployeeat as sent_to_employee_at,
    initial,
    lower(status) as status,
    lower(employeeQualification) as employee_qualification,
    eorclientsignature as eor_client_signature,
    eoremployeesignature as eor_employee_signature,
    employeesignature as employee_signature,
    clientsignature as client_signature,
    voiditems as void_items,
    data,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'eorsow') }}

{% endsnapshot %}