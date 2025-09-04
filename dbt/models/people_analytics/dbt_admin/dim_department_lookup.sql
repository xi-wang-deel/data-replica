-- dim_department_lookup.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'admin',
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

    from {{ source('google_sheets_inhouse_ingestion','department_lookup') }}
    where department is not null
)

select * from final
qualify row_number() over (partition by department_hr order by control_mapping nulls last) = 1 -- removes the new Benefits department that was duplicated in the sheet
