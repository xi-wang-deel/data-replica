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
),

final as (
    select
        a.account_id,
        w.account_website_clean as website,

        --employees
        e.num_employees_enriched,
        e.segment_enriched,
        e.sub_segment_enriched,
        e.num_employees_enriched_source,
        e.num_employees_sources_list,

        --hq country
        c.hq_country_iso_2_enriched,
        c.hq_country_name_enriched,
        c.sub_region_enriched,
        c.region_enriched,
        c.hq_country_iso_2_enriched_source,
        c.hq_country_iso_2_enriched_sources_list

    from accounts as a
        left join websites as w
            on a.account_id = w.account_id

        left join employees as e
            on a.account_id = e.account_id

        left join country as c
            on a.account_id = c.account_id
)

select * from final
