{% snapshot teams_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'team_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced','mass_approve_locked_at'],
  )
}}

select
    id as team_id,
    companyid as company_id,
    organizationid as organization_id,
    ownerid as owner_id,
    name,
    company,
    country,
    picurl as pic_url,
    deelfeepercent as deel_fee_percent,
    invoicereviewdays as invoicereviewdays,
    isautopayenabled as is_auto_pay_enabled,
    iff(name like '%Deel Shield%', true, isdeelshield) as is_deel_shield,
    massapprove as mass_approve,
    approvesrequired as approves_required,
    massapprovelockedat as mass_approve_locked_at,
    iff(name like '%Deel Shield%' and isdeelshield = false, true, false) as is_deel_shield_override,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'teams') }}

{% endsnapshot %}