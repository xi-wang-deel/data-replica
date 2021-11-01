{% snapshot proof_of_address_verifications_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'poa_verification_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as poa_verification_id,
    profileId as profile_id,
    status,
    rejectionReason as rejection_reason,
    personalInfo as personal_info,
    billingAddress as billing_address,
    createdAt as created_at,
    updatedAt as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'proofofaddressverifications') }}

{% endsnapshot %}