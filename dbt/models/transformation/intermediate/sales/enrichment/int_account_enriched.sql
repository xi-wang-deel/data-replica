--int_account_enriched.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

websites as (
    select *
    from {{ ref('int_account_enriched_website') }}
),

employees as (
    select *
    from {{ ref('int_account_enriched_num_employees') }}
),

country as (
    select *
    from {{ ref('int_account_enriched_country') }}
)

select
    a.account_id,
    w.account_website_clean as website,
    e.num_employees_enriched,
    case
        when e.num_employees_enriched between 1 and 50 then 'SMB1'
        when e.num_employees_enriched between 51 and 200 then 'SMB2'
        when e.num_employees_enriched between 201 and 2000 then 'MM'
        when e.num_employees_enriched > 2000 then 'ENT'
        else 'no_segment_attributed'
    end as segment_enriched,
    c.hq_country_iso_2_enriched,
    c.sub_region_enriched,
    c.region_enriched

from accounts as a
    left join websites as w
        on a.account_id = w.account_id

    left join employees as e
        on a.account_id = e.account_id

    left join country as c
        on a.account_id = c.account_id
