{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["daily", "eor"]
) }}


with agg as (
    select
        act.date as d_date,
        day(act.date) as d_day_number,
        act.organization_id,
        act.company_name,
        c.alpha_2 as alpha2_country_id,
        act.eor_employment_country as employment_country,
        c.deel_region as employment_region,
        c.sub_region as employment_subregion,
        act.eor_id,
        act.eor_type,
        act.eor_name,
        count(distinct act.contract_id) as count_active
    from {{ ref('int_contract_activity_daily') }} as act
        left join {{ ref('dim_country') }} as c on act.eor_employment_country = c.alpha_2
    where
        act.is_active_on_date = true
        and not act.eor_is_internal
        and act.contract_type_main = 'eor'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    order by 1, 2, 3
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['d_date', 'd_day_number', 'organization_id',
        'company_name','alpha2_country_id','employment_country','employment_region',
        'employment_subregion','eor_id','eor_type','eor_name','eor_name']) }} as unique_key,
        d_date,
        d_day_number,
        organization_id,
        company_name,
        alpha2_country_id,
        employment_country,
        employment_region,
        employment_subregion,
        eor_id,
        eor_type,
        eor_name,
        count_active
    from agg
)

select *
from final
