{% snapshot deel_employment__payroll_calendar_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_employment_stream', 'payroll_calendar'), except = ['adjusted_pay_date',
    'created_at',
    'cycle_start_date',
    'final_batch_reports_date',
    'payment_receipt_date',
    'payroll_approval_date',
    'payroll_funding_date',
    'payroll_invoicing_date',
    'payroll_processing_date',
    'payroll_submission_date',
    'payslips_published_date',
    'pay_date',
    'soft_gp_g2n_upload_date',
    'time_sheets_cut_off_date',
    'updated_at']) }},
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    adjusted_pay_date::timestamp_ntz as adjusted_pay_date,
    created_at::timestamp_ntz as created_at,
    cycle_start_date::timestamp_ntz as cycle_start_date,
    final_batch_reports_date::timestamp_ntz as final_batch_reports_date,
    payment_receipt_date::timestamp_ntz as payment_receipt_date,
    payroll_approval_date::timestamp_ntz as payroll_approval_date,
    payroll_funding_date::timestamp_ntz as payroll_funding_date,
    payroll_invoicing_date::timestamp_ntz as payroll_invoicing_date,
    payroll_processing_date::timestamp_ntz as payroll_processing_date,
    payroll_submission_date::timestamp_ntz as payroll_submission_date,
    payslips_published_date::timestamp_ntz as payslips_published_date,
    pay_date::timestamp_ntz as pay_date,
    soft_gp_g2n_upload_date::timestamp_ntz as soft_gp_g2n_upload_date,
    time_sheets_cut_off_date::timestamp_ntz as time_sheets_cut_off_date,
    updated_at::timestamp_ntz as updated_at
from
    {{ source('deel_employment_stream', 'payroll_calendar') }}

{% endsnapshot %}
