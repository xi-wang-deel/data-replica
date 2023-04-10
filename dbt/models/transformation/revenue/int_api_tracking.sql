{{
  config(
    materialized = 'incremental',
    schema = 'revenue',
    unique_key = 'unique_record_id',
    on_schema_change = "sync_all_columns",
    tags = ['hourly', 'revenue']
  )
}}

with final as (
    select distinct
        -- IDs
        {{ dbt_utils.surrogate_key(['h.global_parameter_profile_id', 'h.parameter_event_action', 'h.event_timestamp']) }} as unique_record_id,
        h.global_parameter_profile_id as profile_id,

        -- Strings
        h.parameter_partner_name as partner_name,
        concat(p.first_name, ' ', p.last_name) as name,
        p.email,
        p.country,
        p.job_title,
        h.parameter_event_action as action,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        h.event_timestamp as created_at

        -- JSON
    from
        {{ ref('events') }} as h
        left join {{ ref('dim_profile') }} as p
            on h.global_parameter_profile_id = p.profile_id

        where (h.event_name = 'App - Click -  Apps and Integrations - Connect'
                or h.event_name = 'App - Click -  Apps and Integrations - Go To')
            and h.global_parameter_env = 'prod'
            and h.global_parameter_deel_internal = 'false'
            and h.parameter_type = 'Built by Partner'
)

    select * from final
