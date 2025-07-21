-- rpt_prepaid_billing_invoices_year_dates.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'invoice_id',
    tags = ['daily']
) }}

with parent_superseding_reference as (
    select * from {{ ref('rpt_parent_superseding_reference') }}
),

prepaid_billing_client_contracts as (
    select * from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

opportunity_year_dates as (
    select * from {{ ref('rpt_opportunity_year_dates') }}
),

prepaid_billing_invoices as (
    select * from {{ ref('int_prepaid_billing_invoices') }}
    where invoice_id is not null
),

invoice_parent_contract as (
    -- relate invoice with parent opportunity and contract
    select
        i.organization_id,
        i.prepaid_billing_client_contract_id as original_prepaid_billing_client_contract_id,
        i.period_id,
        i.invoice_id,
        i.billing_year,
        psr.child as original_opportunity_id,
        psr.parent as parent_opportunity_id,
        psr.parent_prepaid_billing_client_contract_id,

        i.contract_start_at as original_contract_start_date,
        i.contract_end_at as original_contract_end_date,
        pc.start_date::date as parent_contract_start_date,
        pc.end_date::date as parent_contract_end_date

    from prepaid_billing_invoices as i
        left join parent_superseding_reference as psr
            on i.opportunity_id = psr.child
        left join prepaid_billing_client_contracts as pc
            on psr.parent_prepaid_billing_client_contract_id = pc.prepaid_billing_client_contract_id
),

final as (
    select
        i.*,

        d.unique_key as opportunity_year_dates_unique_key,

        -- order of data accuracy
        coalesce(
            d.order_form_year_start_date, -- parent opportunity
            dateadd('year', i.billing_year - 1, i.parent_contract_start_date),
            dateadd('year', i.billing_year - 1, i.original_contract_start_date)
        ) as order_form_year_start_date,

        coalesce(
            d.order_form_year_end_date, -- parent opportunity
            least(i.parent_contract_end_date, dateadd('year', i.billing_year, i.parent_contract_start_date) - interval '1 day'),
            least(i.original_contract_end_date, dateadd('year', i.billing_year, i.original_contract_start_date) - interval '1 day')
        ) as order_form_year_end_date

    from invoice_parent_contract as i
        left join opportunity_year_dates as d
            on
                i.parent_opportunity_id = d.opportunity_id
                and i.billing_year = d.order_form_year
    -- opportunity_year_dates can be overlapping, so select the maximum installment_year
    qualify 1 = row_number() over (partition by i.invoice_id order by d.order_form_year_start_date desc)
)

select * from final
