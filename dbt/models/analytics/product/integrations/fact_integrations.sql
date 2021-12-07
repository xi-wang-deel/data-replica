{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["product"]
)}}

with
acc_date_series as (
    select
        c.date,
        c.client_profile_id,
        c.contractor_profile_id,
        case when v.vendor_id is not null then 'active' else 'inactive' end as vendor_status,
        ci.organization_name,
        ci.organization_id,
        ci.type,
        ci.created_at,
        ci.team_id,
        ci.accounting_integration_id,
        ci.first_bill,
        ci.latest_bill
    from
        {{ ref('dim_contracts_activity') }} as c
    inner join {{ ref('product_accounting_integrations') }} as ci
        on ci.first_bill <= c.date
            and ci.latest_bill >= c.date
            and c.team_id = ci.team_id
    left join {{ active_snapshot('accounting_vendors_snapshot') }} as v
        on ci.accounting_integration_id = v.accounting_integration_id
               and c.contractor_profile_id::varchar = v.reference
    order by 1,2,3
),

acc_int as (
    select
        date_trunc('week',date) as date,
        organization_id,
        organization_name,
        type as integration_type,
        sum(case when vendor_status = 'active' then 1 else 0 end) as synced,
        sum(case when vendor_status = 'inactive' then 1 else 0 end) as not_synced,
        sum(case when vendor_status = 'active' then 1 else 0 end)::float / count(*) as percent_synced
    from acc_date_series
    where date <= current_date()
    group by 1, 2, 3, 4
),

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
        date_trunc('week',date) as date,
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
),

onboarding_date_series as (
    select
        c.date,
        c.client_profile_id,
        c.contractor_profile_id,
        ci.organization_name,
        ci.organization_id,
        ci.type,
        ci.created_at,
        ci.onboarding_integration_id
    from
        {{ ref('dim_contracts_activity') }} as c
    inner join {{ ref('product_onboarding_integrations') }} as ci
        on ci.created_at <= c.date
        and c.client_profile_id = ci.profile_id
    order by 1,2,3
),

onboarding_int as (
    select
       date_trunc('week', date) as date,
       organization_id,
       organization_name,
       type as integration_type
    from onboarding_date_series
    where date <= current_date()
    group by 1, 2, 3, 4
    order by 1 desc
)

select
   coalesce(ai.date, hi.date, ob.date) as date,
   coalesce(ai.organization_id, hi.organization_id, ob.organization_id) as organization_id,
   coalesce(ai.organization_name, hi.organization_name, ob.organization_name) as organization_name,
   ai.integration_type as accounting_integration_type,
   ai.synced as accounting_contractors_synced,
   ai.not_synced as accounting_contractors_not_synced,
   ai.percent_synced as accounting_percent_synced,
   hi.integration_type as hr_integration_type,
   hi.synced as hr_contractors_synced,
   hi.not_synced as hr_contractors_not_synced,
   hi.percent_synced as hr_percent_synced,
   ob.integration_type as onboarding_integration_type,
   case
       when ai.integration_type is not null then 1
       else 0
   end as has_accounting_integration,
   case
       when hi.integration_type is not null then 1
       else 0
   end as has_hr_integration,
   case
       when ob.integration_type is not null then 1
       else 0
   end as has_onboarding_integration
from acc_int as ai
     full outer join hr_int as hi
        on ai.organization_id = hi.organization_id
        and ai.date = hi.date
     full outer join onboarding_int as ob
        on ai.organization_id = ob.organization_id
        and ai.date = ob.date
order by 1 desc, 2 desc