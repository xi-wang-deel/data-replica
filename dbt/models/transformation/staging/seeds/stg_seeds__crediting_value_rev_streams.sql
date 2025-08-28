-- stg_seeds__crediting_value_rev_streams


{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['crediting_value_rule', 'revenue_stream_id']) }} as uid,
        crediting_value_rule,
        revenue_stream_id,
        comparison_revenue_stream_id,
        contract_category,
        is_payment_credit_date
    from {{ ref('crediting_value_rev_streams') }}
)

select * from final
