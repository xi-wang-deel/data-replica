-- dim_msa_gp_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with public_files_msa as (
    select *
    from {{ ref('stg_deel_public__files') }}
    where key ilike '%_msa.pdf%'
)

, final as (
    select 
        global_payroll.date::date as date,
        -- this regex extracts 5 consecutive digits
        count(distinct regexp_substr(public_files_msa.key, '\\d{5}'))/count(distinct global_payroll.organization_id) as pecr_with_msa,
        count(distinct regexp_substr(public_files_msa.key, '\\d{5}')) as msas
    from {{ ref('fact_gp_activity') }} as global_payroll
    left join public_files_msa
        on global_payroll.organization_id = regexp_substr(public_files_msa.key, '\\d{5}')
    group by all
    order by date desc
)

select * from final