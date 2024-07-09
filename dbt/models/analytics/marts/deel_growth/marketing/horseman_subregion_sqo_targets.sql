-- horseman_subregion_sqo_targets.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with dim_date as ( -- Bring in info of number of days in each month + % of current month, for ease of use in tracking dashboards
    select
        date_trunc(month, date) as date_month,
        count(*) as days_in_month,
        dayofmonth(current_date) - 1 as yesterday_day_of_month,
        iff(date_month = date_trunc(month, current_date - 1), yesterday_day_of_month / days_in_month, 1) as current_month_multiplier
    from {{ ref('dim_date') }}
    group by 1
)

select
    {{ dbt_utils.generate_surrogate_key(['t.target_month',
                                't.region',
                                't.subregion',
                                't.segment',
                                't.qualifying_source_category',
                                't.product'
                                ]
                                ) }} as horseman_subregion_month_id,
    t.*,
    d.current_month_multiplier,
    d.days_in_month
from
    {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }} as t
    left join dim_date as d
        on t.target_month = d.date_month
