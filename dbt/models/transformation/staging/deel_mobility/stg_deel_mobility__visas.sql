--stg_deel_mobility__visas.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as visa_id,
        applicant_id,
        type_id,
        contract_id,
        --strings
        status,
        --numerics

        --dates
        expiration_date,
        --booleans
        sponsored_by_deel as is_sponsored_by_deel,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'visas') }}
    where _fivetran_deleted = false
)

select *
from final
