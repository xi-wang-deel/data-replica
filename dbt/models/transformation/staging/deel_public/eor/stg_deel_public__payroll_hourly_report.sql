-- stg_deel_public__payroll_hourly_report.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['payrollid', 'hourlyreportid']) }} as unique_key,
        payrollid as payroll_id,
        payrollid as payroll_id_2,
        hourlyreportid as hourly_report_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'payrollhourlyreport') }}
    where
        _fivetran_deleted = false
)

select *
from final
