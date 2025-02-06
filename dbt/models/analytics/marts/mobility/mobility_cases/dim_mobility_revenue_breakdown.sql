-- dim_mobility_revenue_breakdown

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['hourly', 'mobility']
  )
}}

with top_10_countries as (
    select
        employment_country,
        sum(revenue_in_usd) as total_revenue
    from {{ ref('rev_mobility') }}
    where
        employment_country is not null
        and revenue_date > current_date - 180
    group by 1
    order by 2 desc
    limit 10
),

top_10_visas as (
    select
        visa_type,
        sum(revenue_in_usd) as total_revenue
    from {{ ref('rev_mobility') }}
    where
        visa_type is not null
        and revenue_date > current_date - 180
    group by 1
    order by 2 desc
    limit 10
),

final as (
    select
        rev.invoice_id,
        rev.case_id,
        rev.employment_country as country,
        rev.visa_type,
        ca.case_type_name,
        ca.status as case_status,
        ca.is_application_case,
        ca.is_completed as is_case_completed,
        ca.applicant_type,
        ca.has_previous_case,
        case
            when contains(rev.case_type_name, 'eor') or con.contract_type_main = 'eor' then 'eor'
            else 'standalone'
        end as standalone_eor_revenue,
        coalesce(tc.employment_country is not null, false) as is_top_10_country,
        coalesce(tv.visa_type is not null, false) as is_top_10_visa_type
    from
        {{ ref('rev_mobility') }} as rev
        left join {{ ref('int_contracts') }} as con
            on rev.contract_id = con.contract_id
        left join {{ ref('int_mobility_cases') }} as ca
            on rev.case_id = ca.case_id
        left join top_10_visas as tv
            on rev.visa_type = tv.visa_type
        left join top_10_countries as tc
            on rev.employment_country = tc.employment_country
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13
)

select *
from final
