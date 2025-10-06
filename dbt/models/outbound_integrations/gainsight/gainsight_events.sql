-- gainsight_events.sql

{{ config(
    materialized = 'incremental',
    unique_key='unique_key',
    transient = false,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    schema = 'gainsight',
    tags = ['gainsight']
) }}

with source_with_active_flag as (
    select
        *,
        boolor_agg(dbt_valid_to is null) over (partition by unique_key) as has_active_record
    from {{ ref('export__gainsight_events_snapshot') }}
    {% if is_incremental() %}
    where dbt_valid_from >= (select max(updated_at) from {{ this }})
    {% endif %}
),

active_records as (
    select *
    from source_with_active_flag
    where dbt_valid_to is null
),

hard_deletes as (
    select *
    from source_with_active_flag
    where has_active_record = false
    qualify row_number() over (partition by unique_key order by dbt_valid_to desc) = 1
),

unioned_events as (
    select
        *,
        null as deleted_at
    from active_records

    union all

    select
        *,
        dbt_valid_to as deleted_at
    from hard_deletes

),

final as (
    select
        unique_key,
        event,
        timestamp,
        organization_id,
        organization_id::text as organization_id_string,
        profile_id,
        tech_id,
        admin_link,
        events_count,
        meta_data,
        greatest(coalesce(deleted_at, '1999-9-1'), dbt_valid_from) as updated_at,
        deleted_at
    from unioned_events
)

select *
from final
