{% snapshot proof_of_address_verifications_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'poa_verification_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as poa_verification_id,
    profileid as profile_id,
    status,
    rejectionreason as rejection_reason,
    personalinfo as personal_info,
    billingaddress as billing_address,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'proofofaddressverifications') }}

{% endsnapshot %}
