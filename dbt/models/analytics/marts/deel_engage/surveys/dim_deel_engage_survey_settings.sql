-- dim_deel_engage_survey_settings

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        survey_setting_id,
        survey_id,
        survey_setting_type_slug,
        survey_setting_value,
        created_at,
        updated_at,
    from {{ ref('stg_deel_hr_suite__survey_settings') }}
)

select * from final
