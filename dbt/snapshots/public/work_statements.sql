{% snapshot work_statements_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'work_statement_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as work_statement_id,
    contractid as contract_id,
    null::number as client_id,
    delegateeid as delegatee_id,

    null::number as job_title_id,
    null::number as seniority_id,
    null::varchar as job_title_name,

    status,
    rate,
    scale,
    scope,
    cyclescale as cycle_scale,
    firstcycleday as first_cycle_day,
    secondcycleday as second_cycle_day,
    cycleend as cycle_end,
    cycleendtype as cycle_end_type,
    firstpaydate as first_pay_date,
    custompaymentduedays as custom_payment_due_days,
    paymentduetype as payment_due_type,
    paymentduedays as payment_due_days,
    firstpayment as first_payment,

    clientsignature as client_signature,
    clientsignedat as client_signed_at,
    contractor_signature,
    contractorsignedat as contractor_signed_at,
    effectivedate as effective_date,
    completiondate as completion_date,
    currency,
    attachment,
    customname as custom_name,
    terminationnoticedays as termination_notice_days,

    onlyclientreports as is_only_client_reports,
    paybeforeweekends as is_pay_before_weekends,

    signedat as signed_at,
    amended_fields,

    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public_stream', 'workstatements') }}

{% endsnapshot %}
