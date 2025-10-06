-- int_retention_core_contracts_daily

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with contract_activity_daily as (
    select
        date,
        contract_id,
        primary_product_code,
        organization_id,
        is_active_on_date
    from {{ ref('int_contract_activity_daily') }}
    where
        primary_product_code in ('ic', 'cor', 'eor')
        and contract_id > 0
        and organization_id is not null
),

contract_revenue_monthly as (
    select
        date_trunc('month', crm.reporting_date) as reporting_month,
        crm.contract_id,
        crm.primary_product_code,
        ic.organization_id,
        min(crm.reporting_date) as first_saas_date_in_month,
        sum(crm.saas_revenue_usd) as saas_revenue_usd_m0
    from {{ ref('int_contract_revenue_daily') }} as crm
        inner join {{ ref('int_contracts') }} as ic
            on crm.contract_id = ic.contract_id::string
    where
        crm.saas_revenue_usd > 0
        and crm.primary_product_code in ('ic', 'cor')
        and crm.contract_id != 'no_contract_attributed'
        and crm.contract_id > 0
        and ic.organization_id is not null
    group by 1, 2, 3, 4
),

activity_range as (
    select
        contract_id,
        primary_product_code,
        organization_id,
        min(date) as start_date,
        max(date) as end_date
    from contract_activity_daily
    group by 1, 2, 3
),

revenue_range as (
    select
        contract_id,
        primary_product_code,
        organization_id,
        min(reporting_month) as start_date,
        -- Adding two more months to stablish the churn month
        last_day(max(reporting_month) + interval '2 months') as end_date
    from contract_revenue_monthly
    group by 1, 2, 3
),

spine_union as (
    select * from activity_range

    union all

    select * from revenue_range
),

contract_revenue_monthly_spine as (
    select
        id.date as reporting_month,
        rr.contract_id,
        rr.primary_product_code,
        rr.organization_id,
        crm.first_saas_date_in_month,
        crm.saas_revenue_usd_m0
    from revenue_range as rr
        left join {{ ref('int_date') }} as id
            on id.date between rr.start_date and rr.end_date
        left join contract_revenue_monthly as crm
            on
                rr.contract_id = crm.contract_id
                and rr.primary_product_code = crm.primary_product_code
                and rr.organization_id = crm.organization_id
                and id.date = crm.reporting_month
    where
        id.date <= current_date
        and id.day = 1
),

contract_revenue_monthly_with_lags as (
    select
        *,
        lag(saas_revenue_usd_m0, 1) over (
            partition by contract_id, primary_product_code, organization_id
            order by reporting_month
        ) as saas_revenue_usd_m1,
        lag(saas_revenue_usd_m0, 2) over (
            partition by contract_id, primary_product_code, organization_id
            order by reporting_month
        ) as saas_revenue_usd_m2
    from contract_revenue_monthly_spine
),

spine_range as (
    select
        contract_id,
        primary_product_code,
        organization_id,
        min(start_date) as start_date,
        max(end_date) as end_date
    from spine_union
    group by 1, 2, 3
),

daily_spine as (
    select
        sr.contract_id,
        sr.primary_product_code,
        sr.organization_id,
        id.date as reporting_date
    from spine_range as sr
        left join {{ ref('int_date') }} as id
            on id.date between sr.start_date and sr.end_date
    where id.date <= current_date
),

contracts_daily as (
    select
        ds.reporting_date,
        ds.contract_id,
        ds.primary_product_code,
        ds.organization_id,
        cad.is_active_on_date,
        crm.saas_revenue_usd_m0,
        crm.saas_revenue_usd_m1,
        crm.saas_revenue_usd_m2,
        crm.first_saas_date_in_month,
        case
            when ds.primary_product_code = 'eor' and cad.is_active_on_date
                then true
            when ds.primary_product_code in ('ic', 'cor') and not cad.is_active_on_date
                then false
            when ds.primary_product_code in ('ic', 'cor') and (crm.saas_revenue_usd_m1 > 0 or crm.saas_revenue_usd_m2 > 0)
                then true
            when ds.primary_product_code in ('ic', 'cor') and crm.saas_revenue_usd_m0 > 0 and ds.reporting_date >= crm.first_saas_date_in_month
                then true
            else false
        end as is_retained_on_date
    from daily_spine as ds
        left join contract_activity_daily as cad
            on
                ds.contract_id = cad.contract_id
                and ds.primary_product_code = cad.primary_product_code
                and ds.organization_id = cad.organization_id
                and ds.reporting_date = cad.date
        left join contract_revenue_monthly_with_lags as crm
            on
                ds.contract_id = crm.contract_id
                and ds.primary_product_code = crm.primary_product_code
                and ds.organization_id = crm.organization_id
                and date_trunc('month', ds.reporting_date) = crm.reporting_month
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'contract_id', 'primary_product_code']) }} as unique_key,
        reporting_date,
        contract_id,
        primary_product_code,
        organization_id,
        is_retained_on_date
    from contracts_daily
)

select *
from final
