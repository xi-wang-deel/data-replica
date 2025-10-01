-- stg_zendesk_support_deel__tickets_field_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy = 'delete+insert',
    unique_key = 'unique_key',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    on_schema_change = 'sync_all_columns',
) }}

with ticket_field_history_base as (
    select
        ta.ticket_id,
        ta.author_id as user_id,
        tae.value:field_name::varchar as field_name,
        tae.value:value::varchar as value,
        ta.created_at as updated,
        ta.flow_published_at,
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'field_name', 'updated']) }} as unique_key
    from {{ source('zendesk_support_stream', 'ticket_audits') }} as ta,
        lateral flatten(input => ta.events) as tae
    where
        tae.value:type::varchar in ('Create', 'Change')
        and tae.value:field_name::varchar not in ('tags')

        -- Undo the full refresh for incremental runs and check how performance goes

        {% if is_incremental() %}
            and ta.created_at >= (select max(s.updated) from {{ this }} as s)
        {% endif %}
),

final as (
    select

        -- IDs
        tc.ticket_id,
        tc.user_id,
        tc.unique_key,
        -- Strings
        tc.field_name,
        tc.value,

        -- Numerics

        -- Booleans
        iff(lead(tc.updated) over (partition by tc.ticket_id, tc.field_name order by tc.updated) is null, true, false) as is_update_active,

        -- Dates

        -- Timestamps
        tc.updated::timestamp_tz as updated,
        tc.flow_published_at::timestamp_tz as _fivetran_synced,
        tc.flow_published_at::timestamp_tz as synced_at

        -- Semi-structured data

    from ticket_field_history_base as tc

    {% if is_incremental() %}
        where not exists (
            select 1
            from {{ this }} as s
            where s.unique_key = tc.unique_key
        )
    {% endif %}

    qualify row_number() over (partition by tc.ticket_id, tc.field_name order by tc.updated desc) = 1 -- Remove duplicated events
)

select *
from final
