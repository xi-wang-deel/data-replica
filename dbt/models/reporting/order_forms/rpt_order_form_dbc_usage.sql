-- rpt_order_form_dbc_usage

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with invoice_dbc_allocation as (
    select *
    from {{ ref('int_dbc_used_allocation') }}
),

-- cte to aggregate redistributed amounts monthly by product, and potentially by contract/type details
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, dbc.paid_at)::date', 'atts.primary_product_code', 'dbc.organization_id']) }}
            as unique_key,
        date_trunc(month, dbc.paid_at)::date as paid_month,
        atts.primary_product_code,
        dbc.organization_id,
        org.name as organization_name,
        -- conditionally select contract id only if it's negative (assuming negative indicates a special internal contract)
        iff(dbc.contract_id < 0, dbc.contract_id, null) as internal_contract_id,
        dbc.child_invoice_type,
        sum(dbc.redistributed_fee_amount_usd) as consumed_dbc_credits
    from invoice_dbc_allocation as dbc
        left join {{ ref('int_invoice_attributes') }} as atts
            on dbc.child_invoice_id = atts.invoice_id
        left join {{ ref('base_organization') }} as org
            on dbc.organization_id = org.organization_id
    group by all
)

select *
from final
