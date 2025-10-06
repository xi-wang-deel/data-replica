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
    try_to_number(deelfeepercent::varchar) as deel_fee_percent,
    invoicereviewdays as invoicereviewdays,
    isautopayenabled as is_auto_pay_enabled,
    iff(name ilike '%shield%' or id in {{ shield_ids }}, true, isdeelshield) as is_deel_shield,
    massapprove as mass_approve,
    approvesrequired as approves_required,
    massapprovelockedat::timestamp_tz as mass_approve_locked_at,
    createdat::timestamp_tz as created_at,
    updatedat::timestamp_tz as updated_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'teams') }}

{% endsnapshot %}