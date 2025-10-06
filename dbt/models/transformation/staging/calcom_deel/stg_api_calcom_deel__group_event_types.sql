-- stg_api_calcom_deel__group_event_types.sql

{{
  config(
    materialized = 'view',
    schema = 'calcom',
    unique_key = 'event_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        event_id,
        parent_id as parent_event_id,
        team_id,

        -- Strings
        event_title,
        event_description,
        event_slug,
        event_length as event_length_minutes,
        membership_role,
        booker_url,
        profile as profile_identifier,
        _audit_created_by as created_by_user,

        -- Numerics

        -- Booleans

        -- Dates
        extracted_date as data_extracted_at,

        -- Timestamps
        _audit_created_date as audit_created_at,

        -- semi-structured data
        parse_json(replace(event_types, 'None', 'null')) as event_types,
        parse_json(replace(profile, 'None', 'null')) as profile,
        metadata as event_metadata

    from {{ source('api', 'cal_group_event_types') }}
    where team_id is not null
    --API Airflow ingest generates duplicates on each run
    and data_extracted_at = (select max(extracted_date) from {{ source('api', 'cal_group_event_types') }})
)

select *
from final
