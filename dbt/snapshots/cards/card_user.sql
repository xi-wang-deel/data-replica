{% snapshot card_user_snapshot %}

{{ config(
    tags = ['card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_user_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


select 
    id as card_user_id,
    reference as contractor_id,
    serviceid as service_id,
    billingaddressid as billing_address_id,
    deliveryaddressid as delivery_address_id,

    firstname as first_name,
    lastname as last_name,
    dateofbirth as date_of_birth,
    nationality,
    email,
    mobile,
    countrycode as country_code,
    integrations,
    integrations['NIUM']['customerHashId']::varchar as customer_hash_id,
    integrations['NIUM']['complianceStatus']::varchar as compliance_status,
    active as is_active,
    verified as is_verified,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_cards', 'users') }}
where 
    serviceid = 4  -- prod

{% endsnapshot %}