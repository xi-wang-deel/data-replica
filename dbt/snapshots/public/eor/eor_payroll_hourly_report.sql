{% snapshot eor_payroll_hourly_report_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payroll_id || hourly_report_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    PayrollId as payroll_id,
    HourlyReportId as hourly_report_id,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'payrollhourlyreport') }}

{% endsnapshot %}
