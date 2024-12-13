-- dim_deel_engage_form_submission_scopes.sql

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
        form_submission_scope_id,
        form_submission_id,
        scopeable_id,
        scopeable_type,
        created_at,
        updated_at
    from {{ ref('stg_deel_engage__form_submission_scopes') }}

)

select * from final
