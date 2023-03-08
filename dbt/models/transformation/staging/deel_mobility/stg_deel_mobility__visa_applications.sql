--stg_deel_mobility__visa_applications.sql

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
        company_id,

        --strings
        status,

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ active_snapshot('deel_mobility__visa_applications_snapshot') }}
)

select *
from final
