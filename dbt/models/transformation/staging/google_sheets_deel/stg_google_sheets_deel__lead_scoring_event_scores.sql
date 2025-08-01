-- stg_google_sheets_deel__lead_scoring_event_scores

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['salesforce']
  )
}}

with raw as (
    select
        -- IDs
        record_unique_key,

        -- Strings
        nullif(event_action, '') as event_action,
        nullif(event_category, '') as event_category,
        nullif(event_override_attribute, '') as event_override_attribute,
        nullif(submitted_by, '') as submitted_by, -- metadata
        nullif(last_updated_by, '') as last_updated_by, -- metadata

        -- Numerics
        new_business_score::numeric as new_business_score,
        existing_business_score::numeric as existing_business_score,

        -- Dates
        start_date::date as start_date,
        nullif(end_date, '')::date as end_date,

        -- Timestamps
        submitted_at::timestamp_ntz as submitted_at, -- metadata
        nullif(last_updated_at, '')::timestamp_ntz as last_updated_at -- metadata

    from {{ source('google_sheets_inhouse_ingestion', 'lead_scoring_event_scores') }}
    where is_deleted::boolean = false
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['event_action', 'event_category', 'event_override_attribute']
        ) }} as event_override_key,
        *
    from raw
)

select * from final