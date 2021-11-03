{% snapshot eor_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'health_provider_id'],
  )
}}

select 
    e.id as eor_id,
    e.userid as profile_id,
    e.teamid as team_id,
    e.eortaxdataid as eor_taxdata_id,
    ifNull(e.healthproviderid, h.health_provider_id) as health_provider_id,
    e.country,
    e.managementcommission as management_commission,
    e.isdeel as is_deel,
    e.enabled as is_enabled,
    e.healthinsurance as has_health_insurance,
    e.paymentdueday as payment_due_day,
    e.workvisa as has_work_visa,
    e.depositaccrualenabled as is_deposit_accrual_enabled,
    e.quotecurrency as quote_currency,
    e.isaffiliate as is_affiliate,
    e.internal as is_internal,
    e._fivetran_deleted,
    e._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_public', 'eors') }} e
    left join {{ source('deel_public', 'eor_health_providers') }} h
        on e.id = h.eor_id
        and h._fivetran_deleted = false

{% endsnapshot %}