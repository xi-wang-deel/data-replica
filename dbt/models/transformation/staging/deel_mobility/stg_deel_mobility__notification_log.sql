-- stg_deel_mobility__notification_log.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
    )
}}

with final as (
    select
        --ids
        id as notification_id,
        configuration_id,
        profile_id,
        visa_applicant_document_id,

        --strings

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- semi-structured

    from {{ source('deel_mobility', 'notification_events') }}
    where _fivetran_deleted = false
)

select *
from final
