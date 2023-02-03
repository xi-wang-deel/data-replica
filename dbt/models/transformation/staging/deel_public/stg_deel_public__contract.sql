{{
  config(
    materialized = 'view',
    schema = 'deel_public',
  )
}}

select
    client_id,
    contractor_id,
    status,
    contract_type
from {{ source('deel_public', 'contract') }}
