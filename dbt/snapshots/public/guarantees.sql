{% snapshot guarantees_snapshot%}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'guarantees_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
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
    plannoticeperiod as plan_notice_period,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_synced,
    _fivetran_deleted,
    current_timestamp() as dbt_snapshot_at
from
     {{ source('postgres_rds_public','guarantees') }}

{% endsnapshot %}