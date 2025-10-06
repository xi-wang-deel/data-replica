-- stg_deel_public__proof_of_address_verifications.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as poa_verification_id,
        profileid as profile_id,
        status,
        rejectionreasons as rejection_reasons,
        otherrejectionreason as rejection_comment,
        verifiererror as verifier_error,
        personalinfo as personal_info,
        billingaddress as billing_address,
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'proofofaddressverifications') }}
    where _fivetran_deleted = false
)

select *
from final
