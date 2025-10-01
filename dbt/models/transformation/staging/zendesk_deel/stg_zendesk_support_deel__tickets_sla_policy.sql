-- stg_zendesk_support_deel__tickets_sla_policy.sql

{{ config(
    materialized = 'incremental',
    incremental_strategy = 'delete+insert',
    transient = false,
    unique_key = 'unique_key',
    schema = 'zendesk_support',
    on_schema_change = 'sync_all_columns',
    tags = ['zendesk_support']
) }}

with base_ticket_sla_assignment as (
    select
        ta.ticket_id,
        ta.created_at as event_timestamp,
        aev.value:value::varchar as sla_policy_title,
        ta.flow_published_at as _record_synced_at,
        row_number() over (partition by ta.ticket_id order by ta.created_at desc) as policy_assigment_order
    from {{ source('zendesk_support_stream', 'ticket_audits') }} as ta,
        lateral flatten(input => ta.events) as aev
    where
        aev.value:field_name::varchar = 'sla_policy'
        and aev.value:value::varchar is not null

        {% if is_incremental() %}
            and ta.created_at >= (select max(tsa.policy_applied_at) from {{ this }} as tsa)
        {% endif %}

    qualify policy_assigment_order = 1 -- Keep only the latest SLA policy assignment per ticket
),

ticket_sla_policy as (
    select distinct
        coalesce(sp.id, sph.id) as sla_policy_id,
        tsa.ticket_id as ticket_id,
        tsa.event_timestamp as policy_applied_at,
        tsa._record_synced_at
    from base_ticket_sla_assignment as tsa
        left join {{ source('zendesk_support_stream', 'sla_policies') }} as sp
            on tsa.sla_policy_title = sp.title
        left join {{ source('zendesk_support', 'sla_policy_history') }} as sph
            on tsa.sla_policy_title = sph.title
),

final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'sla_policy_id', 'policy_applied_at']) }} as unique_key,
        ticket_id,
        sla_policy_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        policy_applied_at::timestamp_tz as policy_applied_at

        -- Semi-structured data

    from ticket_sla_policy
)

select *
from final
