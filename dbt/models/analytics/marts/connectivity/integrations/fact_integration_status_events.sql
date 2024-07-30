-- fact_integration_status_events.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['bi_daily']
) }}

with status_events as (

    select
        event_id,
        integration_id,
        integration_name,
        event_status,
        event_created_at,
        lag(event_status) over (partition by integration_id order by event_created_at) as prev_status,
        case
            when event_status = 'ready' and prev_status = 'auth_required' then 'auth_restored'
            else event_status
        end as integration_status_new
    from {{ ref('stg_deel_integrations__events') }}
    where event_type = 'integration_status_change'

),

integrations as (

    select
        integration_base_id,
        integration_id,
        old_integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_deleted_at
    from {{ ref('int_integrations_base') }}
    where integration_built_by = 'deel'

),

joined as (

    select
        events.event_id,
        integrations.integration_base_id,
        integrations.integration_id,
        integrations.old_integration_id,
        integrations.organization_id,
        integrations.integration_name,
        integrations.integration_category,
        events.integration_status_new as integration_status,
        events.event_created_at,
        integrations.integration_deleted_at

    from integrations
        inner join status_events as events
            on
                integrations.integration_id = events.integration_id
                or integrations.old_integration_id = events.integration_id  /* old integer id of accounting integrations used in the events */

),

auth_deleted_event as ( /* row for auth_deleted event */

    select
        integration_base_id as event_id,
        integration_id,
        old_integration_id,
        organization_id,
        integration_name,
        integration_category,
        'auth_deleted' as integration_status,
        integration_deleted_at as event_created_at
    from integrations
    where
        integration_deleted_at is not null
        and exists (
            select 1 from joined
            where
                joined.integration_id = integrations.integration_id
                or joined.integration_id = integrations.old_integration_id
        )

),


combined as (

    select
        event_id,
        integration_id,
        old_integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_status,
        event_created_at
    from joined
    union all
    select
        event_id,
        integration_id,
        old_integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_status,
        event_created_at
    from auth_deleted_event

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['integration_id', 'integration_status', 'event_created_at']) }} as pk,
        event_id,
        integration_id,
        old_integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_status,

        lag(integration_status) over (partition by integration_id order by event_created_at) as prev_status,
        lead(integration_status) over (partition by integration_id order by event_created_at) as next_status,
        row_number() over (partition by integration_id order by event_created_at) as event_rank,
        iff(next_status is null, true, false) as is_last_status,
        iff(integration_status = 'auth_required' and is_last_status = true, true, false) as is_auth_required_now,

        case
            when prev_status = 'auth_required' and integration_status = 'auth_restored' then
                datediff(
                    'second', lag(event_created_at) over (partition by integration_id order by event_created_at),
                    event_created_at
                )
        end as time_auth_required_to_restored_in_sec,
        case
            when prev_status = 'auth_required' and integration_status = 'auth_deleted' then
                datediff(
                    'second', lag(event_created_at) over (partition by integration_id order by event_created_at),
                    event_created_at
                )
        end as time_auth_required_to_deleted_in_sec,
        iff(is_auth_required_now = true, datediff('minute', event_created_at, current_timestamp), null) as time_still_in_auth_required_in_min,

        event_created_at

    from combined

)

select * exclude (prev_status, next_status)
from final
