-- int_peo_user_events_pivoted.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['pue.deel_profile_id', 'pue.deel_contract_id', 'pue.resource_id']) }} as unique_key,
        pue.deel_profile_id,
        pue.deel_contract_id,
        pue.resource_id,
        prr.prism_resource_request_id,
        min(case when pue.event_type = 'POSITION_REQUESTED' then pue.event_date end) as position_requested_timestamp,
        min(case when pue.event_type = 'POSITION_APPROVED' then pue.event_date end) as position_approved_timestamp,
        min(case when pue.event_type = 'WORK_LOCATION_REQUESTED' then pue.event_date end) as work_location_requested_timestamp,
        min(case when pue.event_type = 'WORK_LOCATION_APPROVED' then pue.event_date end) as work_location_approved_timestamp,
        min(case when pue.event_type = 'RU_STARTED' then pue.event_date end) as ru_started_timestamp,
        min(case when pue.event_type = 'RU_SUBMITTED' then pue.event_date end) as ru_submitted_timestamp,
        min(case when pue.event_type = 'GHQ_STARTED' then pue.event_date end) as ghq_started_timestamp,
        min(case when pue.event_type = 'GHQ_SUBMITTED' then pue.event_date end) as ghq_submitted_timestamp,
        min(case when pue.event_type = 'SERVICES_SELECTED' then pue.event_date end) as services_selected_timestamp,
        min(case when pue.event_type = 'ENTITY_CREATED' then pue.event_date end) as entity_created_timestamp
    from {{ ref('stg_deel_peo__peo_user_events') }} as pue
        left join {{ ref('stg_deel_peo__prism_resource_requests') }} as prr
            on pue.resource_id = prr.public_id
    group by all

)

select *
from final
