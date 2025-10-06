-- stg_seeds__deel_it_linkedin_orgs

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        salesforce_id,
        company_name,
        headquarters_country,
        company_size,
        employee_count,
        employee_growth,
        target_employee_count,
        target_employee_growth,
        jobs_posted,
        industry_l1,
        industry_l2,
        is_customer,
        row_number() over (
            partition by salesforce_id
            order by is_customer desc
        ) as duplicate_count
    from {{ ref('linkedin_orgs') }}

)

select *
from final
where duplicate_count = 1
