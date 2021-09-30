{% snapshot eor_payslips_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payslip_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as payslip_id,
    EORContractId as eor_contract_id,
    EmployeeId as employee_profile_id,
    "FROM" as "from",
    "TO" as "to",
    file as filename,
    lower(status) as status,
    rejectedById as rejected_by_user_id,
    rejectedAt as rejected_at,
    rejectReason as rejected_reason,
    uploaderId as uploader_user_id,
    uploadedAt as uploaded_at,
    createdAt as created_at,
    updatedAt as updated_at,
    deletedAt as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at

from 
    {{ source('postgres_rds_public', 'payslips') }}

{% endsnapshot %}