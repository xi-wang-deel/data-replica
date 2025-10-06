-- stg_google_sheets_deel__prm_entity_handover_feedbacks.sql

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        entity_id,

        -- IDs
        -- Strings
        prm,
        prm_email,
        pim_email,

        -- Numerics
        handover_rating,
        implementation_rating,

        -- Booleans

        -- Dates

        -- Timestamps


        -- Semi-structured data
        comments
        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'prm_entity_handover_feedbacks') }}
)

select *
from final

-- pipeline_error : https://letsdeel.atlassian.net/browse/DR-29005
qualify row_number() over (partition by entity_id order by handover_rating desc) = 1
