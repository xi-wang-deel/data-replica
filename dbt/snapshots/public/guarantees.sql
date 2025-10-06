{% snapshot guarantees_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'guarantees_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as guarantees_id,
    contractid as contract_id,
    policyid as policy_id,
    answers as answers,
    eligible as eligible,
    plan as plan,
    assessment as assessment,
    plannoticeperiod::timestamp_tz as plan_notice_period,
    createdat::timestamp_tz as created_at,
    updatedat::timestamp_tz as updated_at,
    deletedat::timestamp_tz as deleted_at,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    "_meta/op" = 'd' as _fivetran_deleted
from
     {{ source('deel_public_stream','guarantees') }}

{% endsnapshot %}
