-- fact_deel_it_arr_contributions.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
    enabled = false
) }}

with final as (

    select
        -- ids
        unique_key,
        hofy_organization_id,
        revenue_stream_id,

        -- strings
        arr_type,
        company_size_segment,
        new_revenue_type,
        organization_name,
        revenue_stream_name,

        -- numerics
        arr_gbp,
        arr_usd,

        -- booleans
        is_last_day_of_month,

        -- dates
        date_day,
        cohort_start_date

    from {{ ref('stg_hofy_s3__arr_contributions') }}

)

select * from final
