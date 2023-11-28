-- int_salesforce_legalpad_revenue_per_case.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'case_rev_surrogate_key',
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
        c.case_subject,
        c.case_create_date,
        c.case_production_start_date,
        c.case_production_end_date,
        c.has_final_decision,
        c.is_fast_track,
        p.product_name,
        p.unit_price
    from
        {{ ref("int_salesforce_legalpad_cases") }} as c
        left join {{ ref("int_salesforce_legalpad_products_pricebook") }} as p
            on p.product_id = c.primary_product_type
    where c.case_stage not in ('Payment Validation', 'Intakes', 'Case Strategy')
        and c.case_type not in ('Prem Upgrade')
),

substage_field_history as (
    select
        fh.case_history_record_id,
        fh.sf_case_id,
        date_trunc('day', min(fh.created_date)) as field_change_date
    from
        {{ ref("stg_salesforce_legalpad__casehistory") }} as fh
    where
        field = 'Substage__c'
        and (old_value in ('Forms/Support Letter Drafted & Sent')
        or new_value in ('Forms/Support Letter Drafted & Sent'))
    group by 1,2
),

final_decision_field_history as (
    select
        fh.case_history_record_id,
        fh.sf_case_id,
        date_trunc('day', min(fh.created_date)) as field_change_date
    from
        {{ ref("stg_salesforce_legalpad__casehistory") }} as fh
    where
        field = 'stage'
        and new_value in ('Approval Received', 'Denial Received')
    group by 1,2
),

join_ctes as (
    select distinct
        c.sf_case_id,
        c.case_type,
        c.product_name,
        c.case_owner_id,
        c.case_owner,
        c.job_title,
        c.case_subject,
        c.case_status,
        c.case_stage,
        c.case_substage,
        c.case_create_date,
        c.has_final_decision,
        fd.field_change_date as case_closed_date,
        s.field_change_date as case_shipped_date,
        c.unit_price as full_service_price,
        case
            when c.is_fast_track = true then '3000'
            else 0
        end as fast_track_price,
        case
            when c.has_final_decision = true then ((c.unit_price + fast_track_price) * 0.25)
            else (c.unit_price + fast_track_price)
        end as service_price_contribution_25,
        case
            when s.field_change_date is not null then ((c.unit_price + fast_track_price) * 0.75)
            else 0
        end as service_price_contribution_75,
        row_number() over (partition by c.sf_case_id, service_price_contribution_75 order by case_shipped_date desc) as rn
    from
        cases as c
        left join substage_field_history as s
            on s.sf_case_id = c.sf_case_id
        left join final_decision_field_history as fd
            on fd.sf_case_id = c.sf_case_id
),

pivot_union as (
    select
        sf_case_id,
        case_type,
        product_name,
        case_owner_id,
        case_owner,
        job_title,
        case_subject,
        case_status,
        case_stage,
        case_substage,
        case_create_date,
        case_shipped_date as contribution_date,
        service_price_contribution_75 as service_price_contribution
    from
        join_ctes
    where
        join_ctes.rn = 1

    union

    select
        sf_case_id,
        case_type,
        product_name,
        case_owner_id,
        case_owner,
        job_title,
        case_subject,
        case_status,
        case_stage,
        case_substage,
        case_create_date,
        case_closed_date as contribution_date,
        service_price_contribution_25 as service_price_contribution
    from
        join_ctes
)

select
    {{ dbt_utils.generate_surrogate_key(['sf_case_id', 'contribution_date', 'service_price_contribution']) }} as case_rev_surrogate_key,
    *
from pivot_union
