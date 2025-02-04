-- deel_quota_comp_multipliers

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'sales_commissions',
    tags = ['hourly']
) }}

{% set years = range(1, 6) %}
{% set product_types = ['existing_product', 'cross_sell'] %}
{% set weights = [1.00, 0.50, 0.25, 0.20, 0.15] %}
{% set types = ['', 'existing_product_','cross_sell_'] %}


/*================================================
              Users by Day
================================================*/

-- CTE to improve the roll up of the quotas and attainment. This will fix job title, manager, segment and role updates in the middle of the month.
with monthly_user_dimension as (
    select
        to_char(date_trunc(month, ud.partition_date), 'YYYY-MM') as month_date,
        ud.user_id,
        ud.manager_id,
        ud.title,
        ud.region,
        ud.sub_region,
        ud.segment,
        ud.sales_role
    from {{ ref('int_salesforce_users_daily') }} as ud
        left join {{ ref('int_date') }} as d
            on ud.partition_date = dateadd('day', -1, d.date) -- int_date is one day ahead of in_salesforce_users_daily
    where d.is_month_last_day_or_now = 1
),

daily_users as (
    select
        u.partition_date,
        to_char(date_trunc(month, u.partition_date), 'YYYY-MM') as month_date,
        u.user_id,
        mu.manager_id,
        ud.name,
        u.email,
        mu.title,
        mu.region,
        mu.sub_region,
        mu.segment,
        mu.sales_role,
        m.name as manager,
        m.email as manager_email,
        u.role,
        u.is_manager
    from {{ ref('int_salesforce_users_daily') }} as u
        left join {{ ref('stg_salesforce_deel__users') }} as ud --join to get the latest name of the user to avoid duplicate rows when the user changes name
            on u.user_id = ud.user_id
        left join monthly_user_dimension as mu
            on
                mu.month_date = to_char(date_trunc(month, u.partition_date), 'YYYY-MM')
                and u.user_id = mu.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as m --join to get the manager as the manager in users_daily comes with ID instead of name sometimes
            on mu.manager_id = m.user_id

),

users_current as (
    select *
    from {{ ref('salesforce_users') }}

),

dim_date as (
    select
        date,
        date_trunc(month, date) as month_date
    from {{ ref('dim_date') }}
    where month_date between current_date() - 365 and current_date() + 365
),

combined_users as (
    select *
    from daily_users
    union
    select
        d.date as partition_date,
        to_char(d.month_date, 'YYYY-MM') as month_date,
        c.user_id,
        c.manager_id,
        c.name,
        c.email,
        c.title,
        c.region,
        c.sub_region,
        c.segment,
        c.sales_role,
        c.manager_name as manager,
        c.manager_email,
        c.role,
        c.is_manager
    from dim_date as d
        cross join users_current as c
    where d.date > (select max(partition_date) from daily_users) --only get the data from users_current after the last day in the daily_users
),

/*================================================
            Bookings Multipliers
================================================*/
quota_multipliers as (
    select *
    from {{ ref('captivateiq_quota_multipliers') }}
),

year_multipliers as (
    select
        credit_at as crediting_date,
        crediting_month,
        credited_owner_name,
        crediting_owner_type,
        min(credited_owner_job_title) as credited_owner_job_title, -- to remove the "Not Defined" Titles
        credited_owner_id,
        segment,
        credited_owner_email,
        organization_id,
        opportunity_id,
        sum(total_commitment_usd) as sum_total_commitment,
        {% for year in years %}
            coalesce(sum(year_{{ year }}), 0) as sum_year_{{ year }}{% if not loop.last %},{% endif %}
        {% endfor %},

        {# Sum each year based on product_credit_type conditions #}
        {% for product_type in product_types %}
           {% set condition = "product_credit_type = 'existing_product'"
               if product_type == 'existing_product'
               else "(product_credit_type != 'existing_product' or product_credit_type is null)"
           %}
            sum(case when {{ condition }} then total_commitment_usd else 0 end) as sum_{{ product_type }}_total_commitment,
            {% for year in years %}
                sum(case when {{ condition }} then year_{{ year }} else 0 end) as sum_{{ product_type }}_year_{{ year }},
            {% endfor %}
        {% endfor %}

        -- Year multiplier total
        {% for type in types %}
            -- Sum all years times the weight
            (
                {% for year in years %}
                    (coalesce(sum_{{ type }}year_{{ year }}, 0) * {{ weights[year - 1] }})
                    {% if not loop.last %} + {% endif %}
                {% endfor %}
            )
            -- Leftover (total commitment - all 5 years) * 0.15
            + (
                coalesce(
                    sum_{{ type }}total_commitment,
                    (
                        {% for year in years %}
                            coalesce(sum_{{ type }}year_{{ year }}, 0)
                            {% if not loop.last %} + {% endif %}
                        {% endfor %}
                    )
                )
                -
                (
                    {% for year in years %}
                        coalesce(sum_{{ type }}year_{{ year }}, 0)
                        {% if not loop.last %} + {% endif %}
                    {% endfor %}
                )
            ) * 0.15 as {{ type }}year_multiplier,
        {% endfor %}
        --product multiplier

        coalesce(
            product_category_comp != 'PREMIUM'
            and (product_credit_type != 'na' or product_credit_type is null)
            and total_commitment_usd > 0
            and is_product_credit_eligible, false
        ) as product_criteria,

        sum(case when product_category_comp != 'PREMIUM' and product_credit_type = 'existing_product' then 1 else 0 end) as prod_lock_in,
        sum(case when product_category_comp != 'PREMIUM' and (product_credit_type = 'cross_sell' or product_credit_type is null) then 1 else 0 end)
            as prod_cross_sell,

        count(distinct case when product_criteria then product_category_comp end) as total_products,

        count(distinct case when product_criteria and is_product_sor then product_category_comp end) as sor_prod,

        total_products - sor_prod as core_prod

    from {{ ref('rpt_sales_crediting_bookings') }}
    where
        is_credited
    group by all
),

prod_multipliers as (
    select
        ym.*,
        coalesce(qm.cross_sell_multiplier, 1) as prod_multiplier,
        ym.cross_sell_year_multiplier * prod_multiplier as final_cross_sell_attainment, --all reps have cross sell multipliers
        case
            when ym.credited_owner_job_title like 'Account Executive%' then ym.existing_product_year_multiplier * prod_multiplier --only AEs have Expansion Multipliers
            else ym.existing_product_year_multiplier
        end as final_expansion_attainment,
        case
            when ym.credited_owner_job_title like 'Account Executive%' then ym.year_multiplier * prod_multiplier --only AEs have Expansion Multipliers
            else ym.cross_sell_year_multiplier * prod_multiplier + ym.existing_product_year_multiplier
        end as final_attainment

    from year_multipliers as ym
        left join quota_multipliers as qm
            on
                ym.crediting_owner_type = 'CORE' --Specialists dont have Product Mutlipliers
                and ym.sor_prod = qm.sor
                and ym.core_prod = qm.core
                and ym.total_products = qm.total

                --adding date limit in case the multiplier rules change in the future
                and ym.crediting_month >= to_char(qm.valid_from, 'YYYY-MM')
                and ym.crediting_month < to_char(qm.valid_until, 'YYYY-MM')
    group by all
),

booking_attainment as (
    select
        crediting_date,
        crediting_month,
        segment,
        crediting_owner_type,
        credited_owner_job_title,
        credited_owner_email,
        credited_owner_id,
        sum(final_cross_sell_attainment) as cross_sell_attainment,
        sum(final_expansion_attainment) as expansion_attainment
    from prod_multipliers
    where 1 = 1
    group by all
),

bookings_unpivot as (
    select
        crediting_date,
        crediting_month,
        segment,
        crediting_owner_type,
        credited_owner_job_title,
        credited_owner_email,
        credited_owner_id,
        'Bookings' as credit_type,
        case
            when credit_status = 'CROSS_SELL_ATTAINMENT' and credited_owner_job_title = 'Global Workforce Consultant' then 'cross_sell'
            when credit_status = 'CROSS_SELL_ATTAINMENT' then 'new_logo'
            when credit_status = 'EXPANSION_ATTAINMENT' then 'expansion'
        end as credit_status,
        attainment
    from booking_attainment
        unpivot (
            attainment for credit_status in (cross_sell_attainment, expansion_attainment)
        ) as unpiv
),

/*================================================
                 Crediting ARR
================================================*/
crediting_arr_main as ( --detailed view for Logo Points
    select
        crediting_date,
        to_char(crediting_month, 'YYYY-MM') as crediting_month,
        crediting_owner_id,
        crediting_owner_name,
        crediting_window_start,
        coalesce(
            (date_trunc(month, crediting_date) = date_trunc(month, crediting_window_start)) or (year(crediting_window_start) <= 2023),
            false
        ) as is_esmb_logo_point_eligible, --only eligible in the first month of the crediting window (or if it started in 2023)
        'ARR' as credit_type,
        organization_id,
        case when crediting_value_rule in ('GP', 'Engage', 'PEO', 'us_payroll') then 1 else 0 end as sor_prod,
        case when crediting_value_rule = 'HRIS' or sor_prod = 1 then 0 else 1 end as core_prod,
        case
            when crediting_status = 'New' then 'new_logo'
            when crediting_status = 'Expansion' then 'expansion'
            else crediting_status
        end as crediting_status,
        crediting_arr
    from {{ ref('int_sales_crediting_arr') }}
    where is_credited = true

),

crediting_attainment as ( --aggregated view for ARR Attainment
    select
        crediting_date,
        crediting_month,
        crediting_owner_id,
        crediting_owner_name,
        credit_type,
        crediting_status,
        sum(crediting_arr) as attainment
    from crediting_arr_main
    group by all
),

/*================================================
                 Logo Points
================================================*/
logo_points_combine as (

    select
        crediting_date,
        crediting_month,
        credited_owner_id,
        organization_id,
        sum(sor_prod) as sor_prod_per_org,
        sum(core_prod) as core_prod_per_org,
        'bookings' as source
    from year_multipliers
    group by all

    union all

    select
        crediting_date,
        crediting_month,
        crediting_owner_id,
        organization_id,
        sum(sor_prod) as sor_prod_per_org,
        sum(core_prod) as core_prod_per_org,
        'arr' as source
    from crediting_arr_main
    where is_esmb_logo_point_eligible
    group by all

),

logo_points_per_org as (

    select
        min(crediting_date) as crediting_date,
        crediting_month,
        credited_owner_id,
        organization_id,
        -- Each org can only get points based on the first time it appears in the Bookings or ARR table, 2 points if it contained SOR products, 1 point if its only CORE products
        max(case
            when sor_prod_per_org > 0 then 2
            when core_prod_per_org > 0 then 1
        end) as logo_points,
        max(case
            when source = 'arr' and sor_prod_per_org > 0 then 2
            when source = 'arr' and core_prod_per_org > 0 then 1
        end) as arr_logo_points,
        max(case
            when source = 'bookings' and sor_prod_per_org > 0 then 2
            when source = 'bookings' and core_prod_per_org > 0 then 1
        end) as bookings_logo_points

    from logo_points_combine
    group by all
    qualify min(crediting_month) over (partition by organization_id order by crediting_month asc) = crediting_month and logo_points > 0 -- only the first month the org appears for Bookings or ARR is eligible
    order by organization_id, crediting_month

),

logo_points as (

    select
        crediting_date,
        crediting_month,
        credited_owner_id,
        sum(logo_points) as logo_points,
        'Logo Points' as quota_category,
        'new_logo' as quota_sub_category
    from logo_points_per_org
    group by all


),

/*================================================
                  User Quotas
================================================*/
union_quotas as (
    (
        select * from {{ ref('int_deel_sales_employee_quotas') }}
        where quota_month_start_date >= '2024-10-01'
    )
    union all
    (
        select *
        from {{ ref('captivateiq_historical_quota') }}
        where quota_month_start_date < '2024-10-01'
    )
),

quotas as (
    select
        d.date as quota_date,
        q.*,
        date_trunc(quarter, q.quota_month_start_date) as quota_quarter_start_date,
        case
            when month(q.quota_month_start_date) between 1 and 6
                then
                    date_trunc('YEAR', q.quota_month_start_date) -- Start of January
            else
                dateadd(month, 6, date_trunc('YEAR', q.quota_month_start_date)) -- Start of July
        end as quota_half_year_start_date,

        to_char(q.quota_month_start_date, 'YYYY-MM') as quota_month,

        div0(q.monthly_quota_value, extract(day from last_day(q.quota_month_start_date))) as quota_daily,
        sum(quota_daily)
            over (partition by q.sf_user_id, q.quota_category, q.quota_sub_category, q.quota_month_start_date) as month_quota,
        sum(quota_daily)
            over (partition by q.sf_user_id, q.quota_category, q.quota_sub_category, quota_quarter_start_date) as quarter_quota,
        sum(quota_daily)
            over (partition by q.sf_user_id, q.quota_category, q.quota_sub_category, quota_half_year_start_date) as half_year_quota
    from dim_date as d
        left join union_quotas as q
            on date_trunc(month, d.date) = q.quota_month_start_date
),

/*================================================
                 Combine
================================================*/
combine_quota_attainment as (
    select
        u.*,
        q.*,
        case when q.unique_key = 'na' then 'historical_data' else 'ciq' end as quota_source,
        sum(coalesce(b.attainment, c.attainment, l.logo_points)) as daily_attainment,
        sum(daily_attainment)
            over (partition by u.user_id, q.quota_category, q.quota_sub_category, q.quota_month_start_date) as month_attainment,
        sum(daily_attainment)
            over (partition by u.user_id, q.quota_category, q.quota_sub_category, q.quota_quarter_start_date) as quarter_attainment,
        sum(daily_attainment)
            over (partition by u.user_id, q.quota_category, q.quota_sub_category, q.quota_half_year_start_date) as half_year_attainment
    from combined_users as u
        inner join quotas as q
            on
                u.user_id = q.sf_user_id
                and u.partition_date = q.quota_date
        left join bookings_unpivot as b
            on
                u.user_id = b.credited_owner_id
                and u.partition_date = b.crediting_date
                and q.quota_category = b.credit_type
                and q.quota_sub_category = b.credit_status

        left join crediting_attainment as c
            on
                u.user_id = c.crediting_owner_id
                and u.partition_date = c.crediting_date
                and q.quota_category = c.credit_type
                and q.quota_sub_category = c.crediting_status

        left join logo_points as l
            on
                u.user_id = l.credited_owner_id
                and u.partition_date = l.crediting_date
                and q.quota_category = l.quota_category
                and q.quota_sub_category = l.quota_sub_category
    where u.month_date >= '2024-06'
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['captivateiq_employee_id', 'quota_category', 'quota_sub_category', 'partition_date']) }}
            as unique_key,
        quota_source,
        --dates
        partition_date as date,
        month_date,
        quota_half_year_start_date,
        quota_quarter_start_date,
        quota_month_start_date,
        employee_start_date,

        --ids
        captivateiq_employee_id,
        user_id,
        manager_id,

        --user data
        name,
        email,
        title,
        region,
        sub_region,
        segment,
        role,
        sales_role,
        manager,
        manager_email,
        is_manager,

        --quota data
        quota_category,
        quota_sub_category,
        monthly_quota_weighting,
        monthly_quota_ramping,
        half_year_quota,
        quarter_quota,
        month_quota,
        quota_daily,

        --attainment
        half_year_attainment,
        quarter_attainment,
        month_attainment,
        daily_attainment,

        -- quota attainment
        div0(half_year_attainment, half_year_quota) as half_year_quota_attainment,
        div0(quarter_attainment, quarter_quota) as quarter_quota_attainment,
        div0(month_attainment, month_quota) as month_quota_attainment,
        div0(daily_attainment, quota_daily) as daily_quota_attainment
    from combine_quota_attainment
)

select * from final
