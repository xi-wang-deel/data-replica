-- stg_zendesk_support_deel__tickets_tag_history

{{ config(
    materialized = 'incremental',
    incremental_strategy = 'delete+insert',
    transient = false,
    unique_key = 'unique_key',
    schema = 'zendesk_support',
    on_schema_change = 'sync_all_columns',
    tags = ['zendesk_support']
) }}

with base_ticket_tag_history as (
    select
        tg.value::varchar as tag,
        ta.ticket_id,
        ta.created_at as updated,
        ta.author_id as user_id,
        ta.flow_published_at as flow_published_at,
        array_contains(tg.value::variant, taev.value:value::array) as tagged,
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'tag', 'updated']) }} as unique_key
    from {{ source('zendesk_support_stream', 'ticket_audits') }} as ta,
        lateral flatten(input => ta.events) as taev,
        lateral flatten(input => taev.value:previous_value::array) as tg
    where
        taev.value:field_name::varchar = 'tags'

        {% if is_incremental() %}
            and ta.created_at >= (select max(t.updated) from {{ this }} as t)
        {% endif %}
),


-- Implemented for performance reasons instead of using last_value() in the final select
tag_final_state as (
    select
        ticket_id,
        tag,
        tagged as last_tagged_state
    from base_ticket_tag_history
    qualify row_number() over (partition by tag, ticket_id order by flow_published_at desc) = 1
),

final as (
    select

        -- IDs
        t.ticket_id,
        t.user_id,
        t.unique_key,

        -- Strings
        t.tag,

        -- Numerics

        -- Booleans
        t.tagged as is_tagged,
        tfs.last_tagged_state as is_still_tagged,

        -- Dates

        -- Timestamps
        t.updated::timestamp_tz as updated

        -- Semi-structured data

    from base_ticket_tag_history as t
        left join tag_final_state as tfs
            on
                t.ticket_id = tfs.ticket_id
                and t.tag = tfs.tag

    {% if is_incremental() %}
        where not exists (
            select 1
            from {{ this }} as s
            where s.unique_key = t.unique_key
        )
    {% endif %}

    qualify row_number() over (partition by t.ticket_id, t.tag, t.updated order by t.flow_published_at desc) = 1 -- remove duplicated events as identified in the source
)

select *
from final
