{% snapshot eor_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as eor_id,
    userid as profile_id,
    teamid as team_id,
    eortaxdataid as eor_taxdata_id,
    healthproviderid as last_health_provider_id,
    icpid as icp_id,
    legalentityid as legal_entity_id,
    billinglegalentityid as billing_legal_entity_id,
    country,
    try_to_number(managementcommission::varchar) as original_eor_management_commission,
    isdeel as is_deel,
    enabled as is_enabled,
    null::varchar as has_health_insurance,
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
    is_countersign_enabled,
    signatory_position,
    sample_ea_file_name,
    healthinsurance_old as health_insurance_status,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'eors') }}

{% endsnapshot %}
