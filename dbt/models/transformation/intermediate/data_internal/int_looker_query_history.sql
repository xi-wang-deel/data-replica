-- int_looker_query_history.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'looker_history_id',
    transient = false,
    schema = 'data_internal',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

with looker_history_filtered as (

    select *
    from {{ ref('stg_data_observability__looker_query_history') }}
    {% if is_incremental() %} --noqa
    where inserted_at > (select max(extracted_from_looker_at) from {{ this }}) --noqa
    {% endif %} --noqa

),

user_emails as (

    select
        name,
        email
    from {{ ref('stg_snowflake_security_monitoring__t_users_archive') }}
    qualify row_number() over (partition by name order by run_timestamp desc) = 1

),

snowflake_history_filtered as (

    select
        query_id,
        start_time as query_start_time,
        user_name,
        query_text,
        try_parse_json(
            substring(
                lower(query_text),
                position('looker query context' in lower(query_text)) + 22, -- 22 is the length of "looker query context '"
                length(query_text) - position('looker query context' in lower(query_text)) - 22
            )
        ):history_slug::string as history_slug
    from {{ ref('stg_snowflake_security_monitoring__query_history_archive') }}
    where
        user_name = 'LOOKER_USER'
    {% if is_incremental() %} --noqa
        and start_time > (select max(query_start_time) from {{ this }}) --noqa
    {% endif %} --noqa
    qualify row_number() over (partition by history_slug order by start_time desc) = 1

),

final as (

    select

        -- Primary Key
        l.looker_history_id,

        -- IDs
        sf.query_id as snowflake_query_id,
        l.history_slug as looker_history_slug,
        l.query_id as looker_query_id,
        l.user_id as looker_user_id,
        l.dashboard_id_user_defined_only as looker_dashboard_id,
        concat('http://deel.cloud.looker.com/dashboards/', looker_dashboard_id) as looker_dashboard_url,

        -- Strings
        l.history_status as looker_history_status,
        l.history_result_source as looker_history_result_source,
        l.query_explore as looker_explore,
        l.user_name as looker_user_name,
        u.name as snowflake_user_name,
        l.user_email,
        l.dashboard_title as looker_dashboard_title,
        sf.query_text,

        -- Dates
        l.history_created_date as looker_history_created_date,

        -- Timestamps
        sf.query_start_time,
        l.inserted_at as extracted_from_looker_at,

        -- Semi-structured Data
        l.query_fields as looker_query_fields

    from looker_history_filtered as l
        left join snowflake_history_filtered as sf
            on l.history_slug = sf.history_slug
        left join user_emails as u
            on l.user_email = u.email
)

select *
from final
