-- int_salesforce_legalpad_incoming_cases_forecast.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = 'opportunity_line_item_id',
    tags = ['legalpad']
  )
}}

with opportunities_products as (
    select *
    from {{ ref("base_salesforce_legalpad_opportunities_with_product_line_items") }}
),

opportunity_probabilities as (
    select *
    from {{ ref("legalpad_opportunity_probabilities") }}
),

cte_join_table as (
    select distinct
        opportunities_products.opportunity_line_item_id,
        opportunities_products.product_2_id as product_id,
        opportunities_products.opportunity_name,
        opportunities_products.line_item_name,
        opportunities_products.product_name,
        opportunities_products.quantity,
        opportunities_products.list_price,
        opportunity_probabilities.probability as updated_probability,
        opportunities_products.close_date,
        opportunities_products.stage,
        opportunities_products.owner_name,
        opportunities_products.opplineitem_created_date
    from
        opportunities_products
        left join opportunity_probabilities
            on opportunity_probabilities.stage = opportunities_products.stage
    where
        opportunities_products.stage in (
            'New Opportunity',
            'Nurturing',
            'Introduced to AE',
            'AE - Hold',
            'Qualified',
            'Agreement Sent',
            'Booked'
        )
        and opportunities_products.owner_name in (
            'Ahmed Mousa',
            'Alix Cayce',
            'Elisabeth Hoots',
            'Anastasia Pocotilo',
            'Ekaterina Gorbachyova',
            'Josh Blay',
            'Giovanni Henao'
        )
        and opportunities_products.product_name not in (
            'Discount - Deny Resubmission Insurance',
            'I-485 Legal/Service Fee',
            'I-140 Filing Fee',
            'Customer Deposits',
            'L-1 Filing Fees',
            'I-765 EAD Govt Fee (Employment Authorization Document)',
            'I-131 Advanced Parole Govt Fee',
            'Govt Filing Fees',
            'Premium Processing',
            'Fast Track',
            'H-1B Filing Fees (<25 FTE)',
            'H-1B Filing Fees (26+)',
            'I-131 Advanced Parole Govt Fee',
            'I-485 Dependent Legal Fee',
            'L-1 Filing Fees'
        )
)

select *
from cte_join_table
order by opportunity_name asc
