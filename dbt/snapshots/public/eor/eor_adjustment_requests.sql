{% snapshot eor_adjustment_requests_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_eor_experience',
    unique_key = 'adjustment_request_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as adjustment_request_id,
    eorcontractid as eor_contract_id,
    adjustertype as adjuster_type,
    adjusterprofileid as adjuster_profile_id,
    reviewerprofileid as reviewer_profile_id,
    reviewedat as reviewed_at,
    description,
    isrecurring as is_recurring,
    value as amount,
    status,
    declinereason as decline_reason,
    s3fileid as s3_file_id,
    hourlyreportid as hourly_report_id,
    payrollreportcolumnid as payroll_report_column_id,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_eor_experience', 'adjustmentrequest') }}

{% endsnapshot %}