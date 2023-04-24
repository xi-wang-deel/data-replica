{% snapshot legal_entities_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'legal_entity_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as legal_entity_id,
    organizationid as organization_id,
    vatid as vat_id,
    creatorid as creator_profile_id,
    individualprofileid as individual_profile_id,

    name,
    entitytype as entity_type,
    legaltype as legal_type,
    registrationnumber as registration_number,
    
    isdeelshield as is_deel_shield,
    replace(address['country'], '"', '') as country_code,
    replace(address['province'], '"', '') as province,
    replace(address['city'], '"', '') as city,
    replace(address['street'], '"', '') as street,
    replace(address['zip'], '"', '') as zip,
    useaddressaspostaladdress as is_use_addressas_postal_address,

    email,
    phone,
    debughash,

    registrationaddress as registration_address,
    address,
    postaladdress as postal_address,
    payment_method,

    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'legalentities') }}

{% endsnapshot %}

