{% snapshot shield_sows_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'shield_sow_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as shield_sow_id,
    shieldmsadatumid as shield_msa_datum_id,
    documentfileid as document_file_id,
    removeruserid as remover_user_id,
    
    platformfeetype as platform_fee_type,
    platformfee as platform_fee,
    deposit_fee_type,
    depositfee as deposit_fee,

    setupfee as setup_fee,
    consultingfee as consulting_fee,
    additionalfee as additional_fee,
    
    effectivedate as effective_at,
    deletereason as deleted_reason,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'shieldsows') }}

{% endsnapshot %}
