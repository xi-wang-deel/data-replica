-- fact_mobility_case_tags

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_tag_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        c_ta.case_tag_id,
        c_ta.tag_id,
        c_ta.case_id,
        ta.name as tag_name,
        c_ta.created_at,
        c_ta.updated_at
    from
        {{ ref('stg_deel_mobility__case_tags') }} as c_ta
        left join {{ ref('stg_deel_mobility__tags') }} as ta
            on c_ta.tag_id = ta.tag_id
)

select *
from final
