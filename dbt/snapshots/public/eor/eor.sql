{% snapshot eor_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_id',
    strategy = 'timestamp',
    updated_at='_fivetran_synced',
  )
}}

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
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_public', 'eors') }}

{% endsnapshot %}