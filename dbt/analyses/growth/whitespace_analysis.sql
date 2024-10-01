{% set n_countries = range(1,28) %}

with
-- Importing CTEs
sf_account as ( select * from {{ source('salesforce', 'account') }} ),
fact_revenues as ( select * from {{ ref('fact_revenues') }} ),
dim_gp_pricing as ( select * from {{ ref('dim_gp_pricing') }} ),
dim_legal_entity as ( select * from {{ ref('dim_legal_entity') }} ),
dim_contracts as ( select * from {{ ref('dim_contracts') }} ),
dim_country as ( select * from {{ ref('dim_country') }} ),

-- =================================================================
-- CTEs to tidy up the multiple country columns in Salesforce
-- =================================================================
tidy as ( -- Iterate over the n country coulmns and union them as a single country name column and a single employee count column
{%- for n in n_countries %}
    select
        id as account_id,
        deel_company_id_c as deel_organization_id,
        name as account_name,
        owner_id,
        user_c as csm_id,
        billing_country,
        client_segment_c as account_csm_segment,
        team_size_segment_c as team_size,
        LINKED_IN_COMPANY_SIZE_C as linkedin_company_size,
        -- {{n}} as country_n,
        COUNTRY_{{n}}_C as country_name,
        COUNTRY_{{n}}_EMPLOYEE_COUNT_C as country_employee_count,
    from sf_account
    where is_deleted = false
    and COUNTRY_{{n}}_C is not null

    {% if not loop.last %}union all{% endif %}
{% endfor -%}
),

frontier as ( -- Extracts the exact number of employee from Frontier JSON in SF Account
    select * from (
        select
            a.id as account_id,
            a.deel_company_id_c as deel_organization_id,
            a.name as account_name,
            a.owner_id,
            a.user_c as csm_id,
            a.billing_country,
            a.client_segment_c as account_csm_segment,
            a.team_size_segment_c as team_size,
            a.LINKED_IN_COMPANY_SIZE_C as linkedin_company_size,
            c.name as country_name,
            PARSE_JSON(a.frontier_country_employee_headcount_c::variant)[c.name]::number as num_employees_frontier
        from
            sf_account as a
        cross join
            dim_country as c
        where
            not a.is_deleted
    )
    where num_employees_frontier > 0
),

tidy_frontier as ( -- Joins both Salesforce CTEs to combine Linkedin and Frontier employee data
    select distinct
        coalesce(t.account_id, f.account_id) as account_id,
        coalesce(t.deel_organization_id, f.deel_organization_id) as deel_organization_id,
        coalesce(t.account_name, f.account_name) as account_name,
        coalesce(t.owner_id, f.owner_id) as owner_id,
        coalesce(t.csm_id, f.csm_id) as csm_id,
        coalesce(t.billing_country, f.billing_country) as billing_country,
        coalesce(t.account_csm_segment, f.account_csm_segment) as account_csm_segment,
        coalesce(t.team_size, f.team_size) as team_size,
        coalesce(t.linkedin_company_size,f.linkedin_company_size) as linkedin_company_size,
        coalesce(t.country_name, f.country_name) as country_name,
        t.country_employee_count as country_employee_count,
        f.num_employees_frontier as num_employees_frontier
    from
        tidy as t
    full outer join
        frontier as f
        using(account_id, country_name)
),

-- =================================================================
-- CTEs For Pricing Calculations (GP, EOR and IC)
-- =================================================================

gp_pricing as ( -- Gets the GP pricing per employee for breakpoint 1 and minimal fee per entity, on country level
    select
        c.name as country_name,
        avg(case when breakpoint_sequence = 1 then fee end) as avg_platform_fee_1,
        avg(case when bp_seq = 1 then fee end) as avg_platform_fee_2,
        avg(minimum_monthly_fee) as avg_minimum_monthly_fee, 
    from (
        select
            *,
            row_number() over(partition by legal_entity_id order by breakpoint_sequence desc) as bp_seq
        from dim_gp_pricing
    ) as gp
    left join
        dim_legal_entity as le
        using(legal_entity_id)
    left join
        analytics.utils.dim_country as c
        on le.country_code = c.alpha_2 
    group by all
),

ic_eor_pricing as ( -- Gets the average pricing for EOR and IC by country
    select        
        dy.name as country,
        fr.revenue_stream_id,
        sum(fr.revenue_in_usd)/count(distinct contract_id) as rev_per_contract 
    from
        fact_revenues as fr
    left join
        dim_contracts as dc
        using(contract_id)
    left join
        dim_country as dy
        on dy.alpha_2 = dc.country
    where
        fr.revenue_stream_id in (9,28)
        and date_trunc(month, fr.revenue_date) = date_trunc(month, dateadd(month, -1, current_date()))
    group by all 
    having dy.name is not null
),

gp_ic_eor_rev as ( -- Gets the total revenue each acocunt have for EOR, GP, IC, PEO and USP by country during last closed month
    select
        account_id,
        dy.name as country,
        sum(fr.revenue_in_usd) as total_revenue_usd
    from
        fact_revenues as fr
    left join
        dim_contracts as dc
        using(contract_id)
    left join
        dim_country as dy
        on dy.alpha_2 = dc.country
    where fr.revenue_stream_id in (36,9,28,73,64)
    and date_trunc(month, fr.revenue_date) = date_trunc(month, dateadd(month, -1, current_date()))
    group by 1,2
    having dy.name is not null
),

-- =================================================================
-- Calculation CTEs
-- =================================================================

min_max as ( -- Extract the employee count range bounds as integers
    select
        *,

        CASE
            WHEN country_employee_count LIKE '%+' THEN replace(replace(country_employee_count,',',''),'+','')::integer
            ELSE split_part(replace(country_employee_count,',',''), '-', 1)::integer
        END as country_employee_min,
        CASE
            WHEN country_employee_count LIKE '%+' THEN replace(replace(country_employee_count,',',''),'+','')::integer
            ELSE split_part(replace(country_employee_count,',',''), '-', 2)::integer
        END as country_employee_max
    from tidy_frontier
),

pre_calc as ( -- Extracts a middle number and aggregates GP, EOR and IC pricings
    select
        mm.*,

        ((country_employee_min -1 + country_employee_max) / 2)::integer as country_employee_middle,
        case
            when num_employees_frontier is null then ((country_employee_min -1 + country_employee_max) / 2)::integer
            when num_employees_frontier < country_employee_min then country_employee_min
            when num_employees_frontier > country_employee_max then country_employee_max
            else num_employees_frontier
        end as num_employees,
        gp.avg_platform_fee_1,
        gp.avg_platform_fee_2,
        gp.avg_minimum_monthly_fee,
        ic.rev_per_contract as ic_avg_fee,
        eor.rev_per_contract as eor_avg_fee,
        coalesce(num_employees_frontier <= 10, country_employee_count = '1-10') as is_under_ten_employees,
        iff(num_employees_frontier is null, 'LinkedIn','Frontier') as source_employee_count,
    from
        min_max as mm
    left join
        gp_pricing as gp
        using(country_name)
    left join
        ic_eor_pricing as ic
        on mm.country_name = ic.country
        and ic.revenue_stream_id = 28
    left join
        ic_eor_pricing as eor
        on mm.country_name = eor.country
        and eor.revenue_stream_id = 9
),

potential_revenue as ( -- Whitespace = Number of Employees * Avg. GP Entry Platform Fee + Minimum GP Entity Fee - Total GP, EOR and IC fees Revenue (by country)
    select distinct
        pc.*,

        case
            when not is_under_ten_employees and avg_platform_fee_1 is not null then 'GP Pricing'
            when not is_under_ten_employees then null
            when eor_avg_fee is not null then 'EOR Avg Fee'
            when ic_avg_fee is not null then 'IC Avg Fee'
            else 'IC Default Fee'
        end as applied_rule,

        iff(num_employees < 1000, '<1000','>=1000') as gp_breakpoint,
        iff(num_employees < 1000, pc.avg_platform_fee_1, pc.avg_platform_fee_2) as avg_gp_fee,

        pc.num_employees *  iff(num_employees < 1000, pc.avg_platform_fee_1, pc.avg_platform_fee_2) + avg_minimum_monthly_fee as potential_gp_revenue,
        pc.num_employees * coalesce(pc.ic_avg_fee,49) as potential_ic_revenue,
        pc.num_employees * pc.eor_avg_fee as potential_eor_revenue,
        ifnull(gr.total_revenue_usd,0) as total_current_revenue,
        
    from pre_calc as pc
    left join gp_ic_eor_rev as gr
        using(account_id)
),

final as (
    select
        -- STRINGS
        account_id,
        deel_organization_id,
        account_name,
        owner_id,
        csm_id,
        billing_country,
        account_csm_segment,
        team_size,
        country_name,
        applied_rule,
        iff(applied_rule = 'GP Pricing', gp_breakpoint, null) as gp_breakpoint,
        source_employee_count,
        -- NUMBERS
        country_employee_min as num_employees_linkedin_lower,
        country_employee_max as num_employees_linkedin_upper,
        country_employee_middle as num_employees_linkedin_middle,
        num_employees_frontier,
        -- METRICS
        total_current_revenue,
        iff(
            is_under_ten_employees,
            coalesce(eor_avg_fee, ic_avg_fee, 49),
            avg_gp_fee
        ) as fee_per_employee,
        iff(applied_rule = 'GP Pricing', avg_minimum_monthly_fee, null) as fee_per_entity_gp,
        iff(
            is_under_ten_employees,
            coalesce(potential_eor_revenue, potential_ic_revenue),
            potential_gp_revenue
        ) as potential_revenue,
        iff(
            is_under_ten_employees,
            coalesce(potential_eor_revenue, potential_ic_revenue),
            potential_gp_revenue
        ) - total_current_revenue as whitespace
    from potential_revenue
)

select * from final
