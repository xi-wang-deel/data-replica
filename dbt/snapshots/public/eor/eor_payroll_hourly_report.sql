{% snapshot eor_payroll_hourly_report_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payroll_id || hourly_report_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    payrollid as payroll_id,
    hourlyreportid as hourly_report_id,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'payrollhourlyreport') }}

{% endsnapshot %}
