-- dim_mobility_revenue_breakdown

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['daily', 'mobility']
  )
}}

with mobility_revenues as (
    select * from {{ ref('int_mobility_revenues') }}
),

top_10_countries as (
    select
        employment_country,
        sum(revenue_in_usd) as total_revenue
    from mobility_revenues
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
    from mobility_revenues
    where
        visa_type is not null
        and revenue_date > current_date - 180
    group by 1
    order by 2 desc
    limit 10
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['rev.invoice_id', 'rev.revenue_stream_id']) }} as unique_key,
        rev.invoice_id,
        rev.revenue_stream_id,
        rev.case_id,
        rev.employment_country as country,
        coun.deel_region,
        rev.visa_type,
        ca.case_type_name,
        ca.status as case_status,
        ca.is_application_case,
        ca.is_completed as is_case_completed,
        ca.applicant_type,
        ca.has_previous_case,
        rev.contract_type,
        rev.contract_type_main,
        rev.is_revenue_without_contract,
        rev.standalone_eor_revenue,
        lp_users.name as mobility_solutions_consultant,
        lp_users.user_id as mobility_solutions_consultant_id,
        coalesce(tc.employment_country is not null, false) as is_top_10_country,
        coalesce(tv.visa_type is not null, false) as is_top_10_visa_type
    from
        mobility_revenues as rev
        left join {{ ref('int_mobility_cases') }} as ca
            on rev.case_id = ca.case_id
        left join {{ ref('stg_seeds_countries') }} as coun
            on rev.employment_country = coun.alpha_2
        left join {{ ref('base_organization') }} as org
            on rev.organization_id = org.organization_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as acc
            on org.account_id = acc.account_id
        left join {{ ref('stg_salesforce_deel__users') }} as lp_users
            on acc.account_mobility_solutions_consultant_id = lp_users.user_id
        left join top_10_visas as tv
            on rev.visa_type = tv.visa_type
        left join top_10_countries as tc
            on rev.employment_country = tc.employment_country
    group by all
)

select *
from final
