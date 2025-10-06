-- deel_quota_comp_multipliers

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'sales_commissions',
    tags = ['hourly']
) }}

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
    union all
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
    where d.date > (select max(du.partition_date) from daily_users as du) --only get the data from users_current after the last day in the daily_users
),

/*================================================
            Bookings Multipliers
================================================*/
bookings_attainment as (
    select
        (
            case
                when date_trunc(month, bm.crediting_date) != bm.crediting_month or bm.crediting_date is null then bm.crediting_month else
                    bm.crediting_date
            end
        )::date as crediting_date,
        uc.user_id as crediting_owner_id, --not all bookings have owner id, so we use email to map it
        'Bookings' as credit_type,
        case
            when uc.sales_role = 'AE' and bm.product_credit_type = 'cross_sell' then 'new_logo'
            else bm.product_credit_type
        end as credit_status,
        sum(bm.modified_credit) as attainment
    from {{ ref('int_sales_crediting_bookings_modifiers') }} as bm
        left join users_current as uc --adding this join as the credit_owner_id is not populated in the bookings table
            on bm.credited_owner_email = uc.email
    where bm.is_credited
    group by all
),

/*================================================
                 Crediting ARR
================================================*/
crediting_attainment as (
    select
        (
            case
                when date_trunc(month, a.crediting_date) != a.crediting_month or a.crediting_date is null then a.crediting_month else a.crediting_date
            end
        )::date
            as crediting_date,
        a.credited_owner_id as crediting_owner_id,
        'ARR' as credit_type,
        case when lower(a.credit_status) = 'new' then 'new_logo' else lower(a.credit_status) end as crediting_status,
        sum(a.credited_arr) as attainment
    from {{ ref('int_sales_my_sales_arrs') }} as a
    where a.is_credited
    group by all
),

/*================================================
                 Logo Points
================================================*/
logo_points as (

    select
        crediting_date,
        crediting_owner_id,
        count(distinct uid) as logo_points,
        'Logo Points' as quota_category,
        'new_logo' as quota_sub_category
    from {{ ref('int_sales_crediting_new_logos_live_outbound') }}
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
        cast(sum(coalesce(b.attainment, c.attainment, l.logo_points)) as float) as daily_attainment, --cast as float to unsure dependencies dont fail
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
        left join bookings_attainment as b
            on
                u.user_id = b.crediting_owner_id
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
                u.user_id = l.crediting_owner_id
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
