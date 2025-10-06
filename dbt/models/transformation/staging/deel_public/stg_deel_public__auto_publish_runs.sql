-- stg_deel_public__auto_publish_runs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::string as auto_publish_run_id,
        auto_publish_settings_id,


        -- Strings
       coalesce(
        try_parse_json(errors_list), 
        parse_json('[]')
        ) as errors_list,

        --Timestamps
        flow_published_at,
        run_at,
        created_at,
        updated_at

        --Booleans
    from {{ source('deel_public_stream', 'auto_publish_runs') }}
)

select *
from final