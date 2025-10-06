-- stg_hubspot_deel__event_flow_started

{{
  config(
    materialized = 'table',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with raw as (
    select distinct
        -- IDs
        objectid as hubspot_id,

        -- Strings
        lower(property_ue_flow_name) as event_flow_name,
        lower(property_ue_project_name) as event_project_name,
        lower(property_ue_step_name) as event_step_name,
        case
            when event_project_name like ('%eor%') then 'eor'
            when event_project_name like ('%payroll%') then 'gp'
            when event_project_name like any ('%immigration%', '%mobility%') then 'mob'
            when event_project_name like any ('%contractor%', '%clock in%', '%time off%') then 'ic'
            when event_project_name like any ('%engage%', '%performance management%', '%career management%', '%learning management%') then 'eng'
            when event_project_name like ('%deel it%') then 'it'
        end as products_of_interest,
        'page_clicked' as event_action,
        'navattic_demo' as event_category,
        null as event_override_attribute,
        lower(property_ue_project_name) as event_asset,

        -- Dates
        occurredat::date as event_date,

        -- Timestamps
        occurredat as event_at

    from {{ source('hubspot_deel_data_share', 'events_flow_started_1757948') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
          ['hubspot_id', 'event_flow_name', 'event_project_name', 'event_step_name', 'event_at']
        ) }} as unique_key,
        *
    from raw
)

select * from final
