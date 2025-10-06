-- ic_forecast_model_input_due_payment_agg

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

{% set agg_description_list = [
    {
        'agg_column': 'previous_payout_financial_account_id',
        'agg_type': 'financial_account',
        'paid_work_column': 'estimated_paid_work_last_month_financial_account_amount_usd'
    },
    {
        'agg_column': 'previous_payout_custom_payment_method_and_currency',
        'agg_type': 'payment_method_and_currency',
        'paid_work_column': 'estimated_paid_work_last_month_payment_method_and_currency_amount_usd'
    },
    {
        'agg_column': 'payin_currency',
        'agg_type': 'payin_currency',
        'paid_work_column': 'estimated_paid_work_last_month_payin_currency_amount_usd'
    },
    {
        'agg_column': 'previous_payout_currency',
        'agg_type': 'payout_currency',
        'paid_work_column': 'estimated_paid_work_last_month_payout_currency_amount_usd'
    }
] %}

with date_range as (
    select date as generated_date
    from {{ ref('dim_date') }}
    where date between dateadd('year', -3, current_date()) and dateadd('year', 1, current_date())
),

load_due_payments as (
    select
        contract_id,
        payment_cycle_scale,
        {% for agg_description in agg_description_list %}
            {{ agg_description.agg_column }},
            {{ agg_description.paid_work_column }},
        {% endfor %}
        contract_type_group,
        payment_due_at,
        payment_due_date

    from {{ ref('ic_forecast_model_input_due_payment') }}
),

{% for agg_description in agg_description_list %}
    {{ agg_description.agg_type }}_table as (
        select
            dr.generated_date as due_payment_reference_date,
            dp.{{ agg_description.agg_column }}::text as agg_column,
            '{{ agg_description.agg_type }}' as agg_type,
            dp.payment_cycle_scale,
            dp.contract_type_group,
            count(
                distinct case
                    when dp.payment_due_at between dateadd(day, 1, dr.generated_date) and dateadd(day, 2, dr.generated_date) then dp.contract_id
                end
            ) as count_contract_due_next_day,
            avg(
                case
                    when
                        dp.payment_due_at between dateadd(day, 1, dr.generated_date) and dateadd(day, 2, dr.generated_date)
                        then dp.{{ agg_description.paid_work_column }}
                end
            )::number(10, 2) as avg_payment_due_next_day

        from date_range as dr
            left join load_due_payments as dp on dp.payment_due_date between dr.generated_date and dateadd(day, 14, dr.generated_date)
        where
            dp.{{ agg_description.agg_column }} is not null
            and dp.contract_type_group is not null
        group by all
    ),
{% endfor %}

unioned as (
    {% for agg_description in agg_description_list %}
        select *
        from {{ agg_description.agg_type }}_table
        {% if not loop.last %}
            union all
        {% endif %}
    {% endfor %}
),

final as (
    select
        -- IDs

        -- Strings
        {{ dbt_utils.generate_surrogate_key(['payment_cycle_scale', 'contract_type_group',
            'agg_column', 'agg_type', 'due_payment_reference_date']) }} as unique_key,
        payment_cycle_scale,
        contract_type_group,
        agg_column,
        agg_type,

        -- Numerics
        count_contract_due_next_day,
        avg_payment_due_next_day,

        -- Booleans

        -- Dates
        due_payment_reference_date

        -- Timestamps

        -- Semi-structured data

    from unioned
)

select *
from final
