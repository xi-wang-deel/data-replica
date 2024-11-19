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

with user_by_day as (
    select
        to_char(date_trunc(month, partition_date), 'YYYY-MM') as month,
        user_id,
        manager_id,
        name,
        email,
        title,
        region,
        sub_region,
        segment,
        sales_role,
        manager,
        role
    from {{ ref('int_salesforce_users_daily') }}

    -- get the latest user information per month (mainly for role and segment)
    qualify row_number() over (partition by user_id, month order by partition_date desc) = 1
)
,

/*================================================
             Bookings Multipliers
================================================*/
quota_multipliers as (
    select *
    from {{ ref('captivateiq_quota_multipliers') }}
),

year_multipliers as (
    select
        crediting_month,
        credited_owner_name,
        crediting_owner_type,
        credited_owner_job_title,
        credited_owner_id,
        segment,
        credited_owner_email,
        opportunity_id,
        sum(total_commitment_usd) as sum_total_commitment,
        {% for year in years %}
            coalesce(sum(year_{{ year }}), 0) as sum_year_{{ year }}{% if not loop.last %},{% endif %}
        {% endfor %},

        {# Sum each year based on product_credit_type conditions #}
        {% for product_type in product_types %}
            {% set condition = "product_credit_type = 'existing_product'"
                if product_type == 'existing_product'
                else "product_credit_type != 'existing_product'"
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
        sum(case when product_category_comp != 'PREMIUM' and product_credit_type = 'existing_product' then 1 else 0 end) as prod_lock_in,
        sum(case when product_category_comp != 'PREMIUM' and product_credit_type = 'cross_sell' then 1 else 0 end) as prod_cross_sell,
        count(distinct case when product_category_comp != 'PREMIUM' and product_credit_type != 'na' then product_category_comp end) as total_products,
        count(distinct case when product_category_comp != 'PREMIUM' and is_product_sor then product_category_comp end) as sor_prod,
        count(
            distinct case
                when not is_product_sor and product_category_comp != 'PREMIUM' and product_credit_type != 'na' then product_category_comp
            end
        ) as core_prod

    from {{ ref('rpt_sales_crediting_bookings') }}
    where is_credited = true
    group by all
),

prod_multipliers as (
    select
        ym.*,
        coalesce(qm.cross_sell_multiplier, 1) as prod_multiplier,
        ym.cross_sell_year_multiplier * prod_multiplier as final_cross_sell_attainment,
        case
            when ym.credited_owner_job_title = 'Account Executive' then ym.existing_product_year_multiplier * prod_multiplier
            else ym.existing_product_year_multiplier
        end as final_expansion_attainment,
        case
            when ym.credited_owner_job_title = 'Account Executive' then ym.year_multiplier * prod_multiplier
            else ym.cross_sell_year_multiplier * prod_multiplier + ym.existing_product_year_multiplier
        end as final_attainment

    from year_multipliers as ym
        left join quota_multipliers as qm
            on
                ym.prod_cross_sell >= 1
                and ym.crediting_owner_type = 'CORE'
                and ym.sor_prod = qm.sor
                and ym.total_products = qm.total

                --adding date limit in case the multiplier rules change in the future
                and ym.crediting_month >= to_char(qm.valid_from, 'YYYY-MM')
                and ym.crediting_month < to_char(qm.valid_until, 'YYYY-MM')
    group by all


),

booking_attainment as (
    select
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
        crediting_month,
        segment,
        crediting_owner_type,
        credited_owner_job_title,
        credited_owner_email,
        credited_owner_id,
        'Bookings' as credit_type,
        credit_status,
        attainment
    from booking_attainment
        unpivot (
            attainment for credit_status in (cross_sell_attainment, expansion_attainment)
        ) as unpiv


),

/*================================================
                  Crediting ARR
================================================*/
crediting_attainment as (
    select
        crediting_month,
        segment,
        region,
        sub_region,
        credited_owner_id,
        credited_owner_name,
        'ARR' as credit_type,
        credit_status,
        sum(credited_arr) as attainment
    from {{ ref('rpt_sales_crediting_arr') }}
    where is_credited = true
    group by all

),

/*================================================
 todo               Pipeline
================================================*/
/*
pipeline as (


   select
       id,
       account_id,
       owner_id,
       name,
       stage_name,
       amount,
       close_date,
       type,
       next_step,
       date_trunc(month, partition_date) as month,
       partition_date,
       row_number() over (partition by id, month order by partition_date desc) as rn
   from analytics.salesforce.salesforce_opportunities
   qualify rn = 1
   limit 10


),
*/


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

        sum(q.monthly_quota_value)
            over (partition by q.sf_user_id, q.quota_category, q.quota_sub_category, quota_quarter_start_date) as quarter_quota,
        sum(q.monthly_quota_value)
            over (partition by q.sf_user_id, q.quota_category, q.quota_sub_category, quota_half_year_start_date) as half_year_quota
    from union_quotas as q
),


/*================================================
                  Final
================================================*/
final as (
    select
        u.*,
        q.*,
        case when q.unique_key = 'na' then 'historical_data' else 'ciq' end as quota_source,
        sum(coalesce(b.attainment, c.attainment)) as monthly_attainment,
        sum(monthly_attainment)
            over (partition by u.user_id, q.quota_category, q.quota_sub_category, q.quota_quarter_start_date) as quarter_attainment,
        sum(monthly_attainment)
            over (partition by u.user_id, q.quota_category, q.quota_sub_category, q.quota_half_year_start_date) as half_year_attainment
    from user_by_day as u
        inner join quotas as q
            on
                u.user_id = q.sf_user_id
                and u.month = q.quota_month
        left join bookings_unpivot as b
            on
                u.user_id = b.credited_owner_id
                and u.month = b.crediting_month
                and q.quota_category = b.credit_type
                and q.quota_sub_category
                = case
                    when b.credit_status = 'CROSS_SELL_ATTAINMENT' then 'New Business' when b.credit_status = 'EXPANSION_ATTAINMENT' then 'Expansion'
                end
        left join crediting_attainment as c
            on
                u.user_id = c.credited_owner_id
                and u.month = c.crediting_month
                and q.quota_category = c.credit_type
                and q.quota_sub_category = case when c.credit_status = 'New' then 'New Business' else c.credit_status end
    where
        1 = 1
        and u.month >= '2024-06'
    group by all
    order by 2, 1 desc
)

select
    {{ dbt_utils.generate_surrogate_key(['captivateiq_employee_id', 'quota_category', 'quota_sub_category', 'quota_month_start_date']) }}
        as unique_key,
    quota_source,
    --dates
    month,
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

    --quota data
    quota_category,
    quota_sub_category,
    monthly_quota_weighting,
    monthly_quota_ramping,
    half_year_quota,
    quarter_quota,
    monthly_quota_value as month_quota,

    --attainment
    half_year_attainment,
    quarter_attainment,
    monthly_attainment as month_attainment,
    --todo => add number of deals

    --pipeline coverage

    -- quota attainment
    div0(half_year_attainment, half_year_quota) as half_year_quota_attainment,
    div0(quarter_attainment, quarter_quota) as quarter_quota_attainment,
    div0(monthly_attainment, monthly_quota_value) as month_quota_attainment

from final
