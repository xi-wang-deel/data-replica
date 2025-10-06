-- snowflake_account_usage_daily.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['bi_daily']
) }}

{% set usage_types = dbt_utils.get_column_values(
    table=ref('stg_snowflake_public_deel__usage_in_currency_daily'),
    column='usage_type',
    default=['None']
) %}

with remaining_balance_daily as (
    select
        date,
        capacity_balance as daily_remaining_balance
    from {{ ref('stg_snowflake_public_deel__remaining_balance_daily') }}
    qualify row_number() over (partition by date order by capacity_balance desc) = 1
),

daily_credits as (
    select
        usage_date,
        sum(usage) as total_credits,
        {% for type in usage_types %} --noqa: LT02
            sum(case when usage_type = '{{ type }}' then usage end) as "{{ type }}_CREDITS" --noqa: LT02
            {% if not loop.last %}, {% endif %} --noqa: LT02
        {% endfor %}
    from {{ ref('stg_snowflake_public_deel__usage_in_currency_daily') }}
    group by 1
),

daily_spend as (
    select
        usage_date,
        sum(usage_in_currency) as total_spend_usd,
        {% for type in usage_types %} --noqa: LT02
            sum(case when usage_type = '{{ type }}' then usage_in_currency end) as "{{ type }}_SPEND_USD" --noqa: LT02
            {% if not loop.last %}, {% endif %} --noqa: LT02
        {% endfor %}
    from {{ ref('stg_snowflake_public_deel__usage_in_currency_daily') }}
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['rbd.date']) }} as unique_key,
        rbd.date,

        -- Remaining Balance
        rbd.daily_remaining_balance,

        -- Pivoted Columns for Daily Credit Usage
        dc.* exclude usage_date,

        -- Pivoted Columns for Daily Spend in USD
        ds.* exclude usage_date

    from remaining_balance_daily as rbd
        left join daily_credits as dc
            on rbd.date = dc.usage_date
        left join daily_spend as ds
            on rbd.date = ds.usage_date
)

select *
from final
