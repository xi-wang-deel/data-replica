-- int_salesforce_legalpad_revenue_per_case.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'sf_case_id',
    tags = ['legalpad']
  )
}}

with
cases as (
    select
        c.sf_case_id,
        c.case_type,
        c.primary_product_type,
        c.case_owner_id,
        c.case_owner,
        c.job_title,
        c.case_status,
        c.case_stage,
        c.case_substage,
        c.case_create_date,
        c.case_production_start_date,
        c.case_production_end_date,
        c.case_closed_date,
        p.product_name,
        p.unit_price
    from
        {{ ref("int_salesforce_legalpad_cases") }} as c
        left join {{ ref("int_salesforce_legalpad_products_pricebook") }} as p
            on p.product_id = c.primary_product_type
    where c.case_stage not in ('Payment Validation', 'Intakes', 'Case Strategy')
        and c.case_type not in ('Prem Upgrade')
),

stage_field_history as (
    select
        fh.case_history_record_id,
        fh.sf_case_id,
        date_trunc('day', MIN(fh.created_date)) as field_change_date
    from
        {{ ref("stg_salesforce_legalpad__casehistory") }} as fh
    where
        field = 'stage'
        and old_value not in ('LCA')
        and new_value in ('Shipping', 'Awaiting Adjudication')
    group by 1,2
),

join_ctes as (
    select distinct
        c.sf_case_id,
        c.case_type,
        c.primary_product_type,
        c.case_owner_id,
        c.case_owner,
        c.job_title,
        c.case_status,
        c.case_stage,
        c.case_substage,
        c.case_create_date,
        c.case_production_start_date,
        c.case_production_end_date,
        c.case_closed_date,
        s.field_change_date as case_shipped_date,
        case
            when c.case_closed_date is null then s.field_change_date
            else c.case_closed_date
        end as clean_date,
        c.product_name,
        c.unit_price as service_price,
        case
            when c.case_closed_date is null then (c.unit_price * 0.75)
            else c.unit_price
        end as service_price_contribution
    from
        cases as c
        left join stage_field_history as s
            on s.sf_case_id = c.sf_case_id
)

select *
from join_ctes
