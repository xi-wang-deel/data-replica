{% snapshot teams_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'team_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

{%- set shield_ids = "(28804, 110111, 110113, 110116, 110293, 110447, 112149, 112592)" -%}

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
    iff(name like '%Deel Shield%' or id in {{ shield_ids }}, true, isdeelshield) as is_deel_shield,
    massapprove as mass_approve,
    approvesrequired as approves_required,
    massapprovelockedat as mass_approve_locked_at,
    iff((name like '%Deel Shield%' or id in {{ shield_ids }}) and isdeelshield = false, true, false) as is_deel_shield_override,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'teams') }}

{% endsnapshot %}