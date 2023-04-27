{% snapshot servicereports_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'servicereports_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as servicereports_id,
    profileid as profile_id,
    periodid as period_id,
    amount,
    equipmentid as equipment_id,
    count,
    description,
    contractid as contract_id,
    organizationid as organization_id,
    type,
    invoiceid as invoice_id,
    teamid as team_id,
    dpaagreementid as dpa_agreement_id,
    guaranteeid as guarantee_id,
    hofy_equipment_id,
    wework_access_id,
    status,

    createdat as created_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'servicereports') }}

{% endsnapshot %}