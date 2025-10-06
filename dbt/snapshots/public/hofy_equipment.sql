{% snapshot hofy_equipment_snapshot %}

{{ config(
    tags = ['hourly', 'hofy_equipment_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'hofy_equipment_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as hofy_equipment_id,
    assignment_id,
    variant_id,
    contract_id,
    rental_term,
    brand,
    product_name,
    category,
    status,
    monthly_invoicing_start_date,
    created_at,
    updated_at,
    collection_requested_at,
    delivered_at,
    cast(null as timestamptz) as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public_stream', 'hofy_equipments') }}


{% endsnapshot %}
