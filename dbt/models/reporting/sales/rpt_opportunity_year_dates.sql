-- rpt_opportunity_year_dates.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with salesforce_opportunity_line_items_years as (
    -- checking salesforce line_items for the start and end date for each order form year
    -- this is what the customer sees as year 1/2/3/etc.
    -- sometimes not aligned with contract start and end date because of reasons like coterms, custom durations, etc.
    select
        li.opportunity_id,
        o.quote_id is not null as has_quote,
        o.order_form_start_date,
        o.order_form_end_date,

        -- details per year
        case
            when o.opportunity_type = 'Auto-Renewal' then 1
            else regexp_substr(li.order_form_year, 'Year (\\d)', 1, 1, 'e', 1)::int
        end as order_form_year,

        min(li.order_form_start_date) as min_year_start_date,

        -- modify end date if it is >= 24 months (clearly wrong)
        max(li.order_form_end_date) as agg_max_year_end_date,
        case
            when
                datediff(month, min_year_start_date, agg_max_year_end_date + interval '1 month') >= 24
                then min_year_start_date + interval '1 year' - interval '1 day'
            else agg_max_year_end_date
        end as max_year_end_date

    from {{ ref('stg_salesforce_deel__opportunity_line_items') }} as li
        left join {{ ref('stg_salesforce_deel__opportunities') }} as o
            on li.opportunity_id = o.opportunity_id
    where li.order_form_year rlike 'Year \\d.*'
    group by all
),

add_opportunity_length_years as (
    select
        *,
        max(order_form_year) over (partition by opportunity_id) as opportunity_length_years
    from salesforce_opportunity_line_items_years
),

year_generator as (
    -- generate a row from 1 to 20
    select seq4() + 1 as order_form_year
    from table(generator(rowcount => 20))
),

opportunity_years_spine as (
    -- proper spine of all years in each opportunity
    select distinct
        {{ dbt_utils.generate_surrogate_key(['o.opportunity_id', 'g.order_form_year']) }} as unique_key,
        o.opportunity_id,
        o.has_quote,
        o.order_form_start_date,
        o.order_form_end_date,
        o.opportunity_length_years,
        g.order_form_year
    from add_opportunity_length_years as o
        left join year_generator as g
            on o.opportunity_length_years >= g.order_form_year
),

final as (
    select
        s.*,

        -- fixing start and end dates for each year
        o.min_year_start_date as start_date_from_line_items,
        o.max_year_end_date as end_date_from_line_items,


        lag(o.max_year_end_date, 1, null) over (partition by s.opportunity_id order by s.order_form_year asc) as prev_max_year_end_date,
        lead(o.min_year_start_date, 1, null) over (partition by s.opportunity_id order by s.order_form_year asc) as next_min_year_start_date,

        -- use approximation if start and end date are not available
        case
            when start_date_from_line_items is not null then greatest_ignore_nulls(o.min_year_start_date, prev_max_year_end_date + interval '1 day')
            else dateadd(year, s.order_form_year - 1, s.order_form_start_date)
        end as order_form_year_start_date,

        case
            when end_date_from_line_items is not null then greatest_ignore_nulls(o.max_year_end_date, next_min_year_start_date - interval '1 day')
            else least(s.order_form_end_date, dateadd(year, s.order_form_year, s.order_form_start_date) - interval '1 day')
        end as order_form_year_end_date

    from opportunity_years_spine as s
        left join add_opportunity_length_years as o
            on
                s.opportunity_id = o.opportunity_id
                and s.order_form_year = o.order_form_year
)

select * exclude (prev_max_year_end_date, next_min_year_start_date) from final
