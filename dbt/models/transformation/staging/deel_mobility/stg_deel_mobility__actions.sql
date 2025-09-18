--stg_deel_mobility__actions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as action_id,
        process_id,

        --strings
        user_type,
        action_type,
        meta_data['name']::string as name,
        meta_data['hasAiDecision']::boolean as has_ai_decision,
        meta_data['submittedBy']::string as submitted_by,
        meta_data['type']::string as type,

        --boolean
        is_optional,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        due_date::timestamp_tz as due_date,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        --semi-structured
        parse_json(meta_data) as meta_data

    from {{ source('deel_mobility_stream', 'actions') }}
    where "_meta/op" != 'd'
)

select *
from final
