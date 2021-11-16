{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["product"]
)}}

with
 hr_date_series as (
    select
        c.date,
        c.client_profile_id,
        c.contractor_profile_id,
        case when v.provider_id is not null then 'active' else 'inactive' end as vendor_status,
        ci.organization_name,
        ci.organization_id,
        ci.type,
        ci.created_at,
        ci.team_id,
        ci.hr_integration_id
    from
        {{ ref('dim_contracts_activity') }} as c
    inner join {{ ref('product_hr_integrations') }} as ci
        on ci.created_at <= c.date
        and c.team_id = ci.team_id
    left join {{ active_snapshot('hr_employee_mappings_snapshot') }} as v
        on ci.hr_integration_id = v.hr_integration_id
        and c.contractor_profile_id::varchar = v.reference
    order by 1,2,3
),

hr_int as (
    select
        date_trunc('month',date) as date,
        organization_id,
        organization_name,
        type as integration_type,
        sum(case when vendor_status = 'active' then 1 else 0 end) as synced,
        sum(case when vendor_status = 'inactive' then 1 else 0 end) as not_synced,
        sum(case when vendor_status = 'active' then 1 else 0 end)::float / count(*) as percent_synced
    from hr_date_series
    where date <= current_date()
    group by 1, 2, 3, 4
    order by 1 desc
)

select
    hi.date,
    hi.organization_id,
    hi.organization_name,
    hi.integration_type,
    hi.synced,
    hi.not_synced,
    hi.percent_synced,
    case
        when foa.total_contracts_active >= 0
        then 1
        else 0
    end as is_company_active
from hr_int as hi
left join {{ ref('fact_organization_activity') }} as foa
    on foa.date = hi.date
    and foa.organization_id = hi.organization_id
order by 1 desc, 2 desc