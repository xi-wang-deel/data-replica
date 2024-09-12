{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["daily", "eor"]
) }}


with final as (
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
    from {{ ref('int_all_contracts_activity') }} as act
        left join {{ ref('dim_country') }} as c on act.eor_employment_country = c.alpha_2
    where
        act.is_active_on_date = true
        and not act.eor_is_internal
        and act.contract_type_main = 'eor'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    order by 1, 2, 3
)

select *
from final
