{% snapshot shield_msa_data_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'shield_msa_datum_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as shield_msa_datum_id,
    contractid as contract_id,
    interestrate as interest_rate,
    interestratecalculationtype as interest_rate_calculation_type,
    initialterm as initial_term,
    renewalterm as renewal_term,
    nextrenewalat as next_renewal_at,
    createdat as created_at,
    updatedat as updated_at,
    null::timestamp as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'shieldmsadata') }}

{% endsnapshot %}
