{% snapshot eor_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced'],
  )
}}

--'first_payroll_lock', 'first_payroll_end', 'payroll_cycle_type', 'is_invoice_breakdown_enabled', 'pay_day_type', 'pay_day'],

select 
    id as eor_id,
    userid as profile_id,
    teamid as team_id,
    eortaxdataid as eor_taxdata_id,
    healthproviderid as last_health_provider_id,
    country,
    managementcommission as management_commission,
    isdeel as is_deel,
    enabled as is_enabled,
    healthinsurance as has_health_insurance,
    paymentdueday as payment_due_day,
    workvisa as has_work_visa,
    depositaccrualenabled as is_deposit_accrual_enabled,
    quotecurrency as quote_currency,
    isaffiliate as is_affiliate,
    internal as is_internal,
    firstpayrolllock as first_payroll_lock,
    secondpayrolllock as second_payroll_lock,
    firstpayrollend as first_payroll_end,
    payrollcycletype as payroll_cycle_type,
    isinvoicebreakdownenabled as is_invoice_breakdown_enabled,
    paydaytype as pay_day_type,
    payday as pay_day,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_public', 'eors') }}

{% endsnapshot %}