--stg_deel_mobility__visas.sql

{{ config(
    materialized = "view",
    schema = "deel_mobility",
    tags = ["hourly", "transform"]
) }}

with final as (
    select
        --ids
        id,
        applicant_id,
        type_id,

        --strings

        --numerics

        --dates
        expiration_dates,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'visas') }}
)

select *
from final
