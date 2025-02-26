-- ic_forecast_model_input_payin_agg

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

{% set agg_description_list = [
    {'agg_column': 'previous_payout_financial_account_id', 'agg_type': 'financial_account'},
    {'agg_column': 'previous_payout_custom_payment_method_and_currency', 'agg_type': 'payment_method_and_currency'},
    {'agg_column': 'payin_currency', 'agg_type': 'payin_currency'},
    {'agg_column': 'previous_payout_currency', 'agg_type': 'payout_currency'}
] %}


with load_payin as (
    select
        {% for agg_description in agg_description_list %}
            {{ agg_description.agg_column }},
        {% endfor %}
        coalesce(payment_cycle_scale, 'not_available') as payment_cycle_scale,
        coalesce(contract_type_group, 'not_available') as contract_type_group,
        date_trunc('day', created_at)::date as created_date,
        amount_usd,
        contract_id

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
),

{% for agg_description in agg_description_list %}
    {{ agg_description.agg_type }}_table as (
        select
            payment_cycle_scale,
            contract_type_group,
            {{ agg_description.agg_column }}::text as agg_column,
            '{{ agg_description.agg_type }}' as agg_type,
            sum(amount_usd) as sum_amount_usd,
            count(contract_id) as count_contract_id,
            created_date
        from load_payin
        where {{ agg_description.agg_column }} is not null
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
        {{ dbt_utils.generate_surrogate_key(['agg_column', 'agg_type', 'payment_cycle_scale', 'contract_type_group', 'created_date']) }}
            as unique_key,

        -- Strings
        payment_cycle_scale,
        contract_type_group,

        -- Numerics
        agg_column,
        agg_type,
        sum_amount_usd,
        count_contract_id,

        -- Booleans

        -- Dates
        created_date

        -- Timestamps

        -- Semi-structured data

    from unioned
)

select *
from final
