{% snapshot deel_peo__peo_contracts_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    -- IDs
    id,
    deel_contract_id,
    deel_address_id,
    deel_contract_oid,

    -- Strings
    peo_contract_status,
    citizen_status,
    state_code,
    zip_code,
    address,
    city,
    first_name,
    last_name,

    -- Timestamps
    created_at,
    updated_at,

    -- Fivetran flags
    _fivetran_synced,
    _fivetran_deleted

from {{ source('deel_peo', 'peo_contracts') }}


{% endsnapshot %}