{% snapshot deel_public__shield_contracts_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'contractId',
    strategy = 'check',
    check_cols = 'all'
  )
}}


select
    {{ dbt_utils.star(source('deel_public', 'shieldagreementdatumcontractconnections')) }},
    null as deleted_at
from
    {{ source('deel_public', 'shieldagreementdatumcontractconnections') }}
where not _fivetran_deleted
{% endsnapshot %}
