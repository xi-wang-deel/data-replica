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
        -- opp
        li.opportunity_id,
        o.quote_id is not null as has_quote,
        o.order_form_start_date,
        o.order_form_end_date,

        -- per year
        case
            when o.opportunity_type = 'Auto-Renewal' then 1
            else regexp_substr(li.order_form_year, 'Year (\\d)', 1, 1, 'e', 1)::int
        end as order_form_year,
        min(li.order_form_start_date) as year_start_date_from_line_items,
        max(li.order_form_end_date) as year_end_date_from_line_items

    from {{ ref('stg_salesforce_deel__opportunity_line_items') }} as li
        left join {{ ref('stg_salesforce_deel__opportunities') }} as o
            on li.opportunity_id = o.opportunity_id
    where li.order_form_year rlike 'Year \\d.*'
    group by all
),

agg_opp_details as ( -- opp grain
    select
        opportunity_id,
        has_quote,
        order_form_start_date,
        order_form_end_date,
        max(order_form_year) as opportunity_length_years,
        min(year_start_date_from_line_items) as order_form_start_date_from_line_items,
        max(year_end_date_from_line_items) as order_form_end_date_from_line_items,
        min(case when order_form_year = 1 then year_end_date_from_line_items end) as year_1_end_date_from_line_items
    from salesforce_opportunity_line_items_years
    group by all
),

year_generator as (
    -- generate a row from 1 to 20
    select seq4() + 1 as order_form_year
    from table(generator(rowcount => 20))
),

opp_years_spine as (
    -- proper spine of all years in each opportunity
    select distinct
        {{ dbt_utils.generate_surrogate_key(['o.opportunity_id', 'g.order_form_year']) }} as unique_key,
        o.*,
        g.order_form_year
    from agg_opp_details as o
        left join year_generator as g
            on o.opportunity_length_years >= g.order_form_year
),

opp_years as (
    select
        -- spine
        s.unique_key,
        s.opportunity_id,
        s.opportunity_length_years,
        s.order_form_year,

        -- opp
        s.has_quote,
        s.order_form_start_date,
        s.order_form_end_date,
        s.order_form_start_date_from_line_items,
        s.order_form_end_date_from_line_items,
        s.year_1_end_date_from_line_items,

        -- line item
        li.year_start_date_from_line_items,
        li.year_end_date_from_line_items,

        -- previous year's end and next year's start line item data
        lag(li.year_end_date_from_line_items, 1, null) over (partition by s.opportunity_id order by s.order_form_year asc) as prev_max_year_end_date,
        lead(li.year_start_date_from_line_items, 1, null)
            over (partition by s.opportunity_id order by s.order_form_year asc)
            as next_min_year_start_date

    from opp_years_spine as s
        left join salesforce_opportunity_line_items_years as li
            on
                s.opportunity_id = li.opportunity_id
                and s.order_form_year = li.order_form_year
),

calculation as (
    select
        *,

        -- bad data: when a year has missing start/end dates, or line items overlap
        boolor_agg(
            year_start_date_from_line_items is null
            or year_end_date_from_line_items is null
            or coalesce(prev_max_year_end_date > year_start_date_from_line_items, false)
            or coalesce(year_end_date_from_line_items > next_min_year_start_date, false)
        ) over (partition by opportunity_id) as has_bad_line_item_data,

        -- flag if calculating end dates based on adding year(s) to the year_1_end_date would obtain valid end dates for all years
        booland_agg(
            case
                when order_form_year = 1 -- first year
                    then year_1_end_date_from_line_items is not null
                when order_form_year = opportunity_length_years -- last year
                    then dateadd(year, order_form_year - 1, year_1_end_date_from_line_items) = order_form_end_date_from_line_items
                else
                    dateadd(year, order_form_year - 1, year_1_end_date_from_line_items) < order_form_end_date_from_line_items
            end
        ) over (partition by opportunity_id) as is_offset_end_date_valid_for_all_years,

        case
            when has_bad_line_item_data = false
                then year_start_date_from_line_items
            when is_offset_end_date_valid_for_all_years = true
                then dateadd(year, order_form_year - 2, year_1_end_date_from_line_items + interval '1 day')
            when has_quote = true
                then coalesce(order_form_start_date_from_line_items, order_form_start_date)
            else
                coalesce(order_form_start_date, order_form_start_date_from_line_items)
        end as order_form_year_start_date,

        case
            when has_bad_line_item_data = false
                then year_end_date_from_line_items
            when is_offset_end_date_valid_for_all_years = true
                then dateadd(year, order_form_year - 1, year_1_end_date_from_line_items)
            when has_quote = true
                then coalesce(order_form_end_date_from_line_items, order_form_end_date)
            else
                coalesce(order_form_end_date, order_form_end_date_from_line_items)
        end as order_form_year_end_date

    from opp_years
),

final as (
    select * from calculation
    where
        order_form_year_start_date is not null
        and order_form_year_end_date is not null
)

select * from final
