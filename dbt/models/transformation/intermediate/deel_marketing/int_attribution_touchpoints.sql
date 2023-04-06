{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}


with prospects as (
    select * from {{ ref('salesforce_prospects') }}
),

sf_touches as (
    select * from {{ ref('stg_salesforce_deel__campaign_members') }}
),

heap_sessions as (
    select * from {{ ref('base_sessions') }}
),

heap_touchpoints as (
    select
        heap_sessions.surrogate_campaign_id,
        prospects.prospect_id,
        prospects.contact_id,
        'heap' as touchpoint_source,
        heap_sessions.heap_session_time as touched_at
    from prospects
            join heap_sessions on prospects.heap_id = heap_sessions.heap_user_id
    where datediff('days', heap_sessions.heap_session_time, prospects.prospect_created_at) < 365
),

campaign_touchpoints as (
    select
        surrogate_campaign_id,
        prospect_id,
        contact_id,
        'salesforce' as touchpoint_source,
        created_at as touched_at
    from sf_touches
),

unioned as (
    select * from campaign_touchpoints
    union
    select * from heap_touchpoints
)

select
    {{ dbt_utils.surrogate_key(['surrogate_campaign_id',
                                'prospect_id',
                                'touchpoint_source',
                                'touched_at']
                                ) }} as touchpoint_id,
    *
from unioned
