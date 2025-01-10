-- dim_department_lookup.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'dbt_admin',
        tags = ['people']
    )
}}


with final as (
    select
        parent_department,
        department as department_hr,
        current_biz_control_mapping as control_mapping,
        hr_business_partner,
        hrbp_email,
        dept_head,
        finance_department_mapping


    from people_analytics_raw.google_sheets.department_lookup
)

select * from final
