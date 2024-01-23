{% snapshot advances_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'advance_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as advance_id,
    profileid as profile_id,
    contractid as contract_id,
    status,
    purchasedamount as purchased_amount,
    advanceamount as advance_amount,
    discountrate as discount_rate,
    discountamount as discount_amount,

    agreedat as agreed_at,
    pendingat as pending_at,
    approvedat as approved_at,
    settledat as settled_at,
    declinedat as declined_at,
    duedate as due_date,

    createdat as created_at,
    updatedat as updated_at,

    _fivetran_deleted,
    _fivetran_synced,

    automationruleid as automation_rule_id,
    approvalrequiredreason as approval_required_reason,
    limit_amount,
    limit_version,
    tos_version

from
    {{ source('deel_public', 'advances') }}

{% endsnapshot %}
