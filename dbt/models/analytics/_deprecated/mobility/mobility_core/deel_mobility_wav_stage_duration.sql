-- deel_mobility_wav_stage_duration.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}


with final as (
    select
        sd.unique_key,
        sd.id,
        sd.status,
        sd.hours_to_process,
        sd.is_last_stage
    from
        {{ ref('int_deel_mobility__wav_stage_duration') }} as sd
        inner join {{ ref('deel_mobility_work_authorization_verifications') }} as wav
            on wav.id = sd.id
)

select *
from final
