--int_account_enrichment_employee_clean_up.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}


with employee_clean_up as (
    select
        a.account_id,
        regexp_replace(split_part(a.sfdc_employees, '-', 1), '[^0-9]') as sfdc_employees_clean,
        replace(split_part(replace(a.crunchbase_employees, '+', ''), '-', 1), 'Nov', 11) as crunchbase_employees_clean,

        greatest(coalesce(sfdc_employees_clean, 0), coalesce(a.sfdc_2_employees, 0)) as sfdc_admin_employee_match,
        case when w.sfdc_zoominfo_domain_match then greatest(coalesce(a.zoominfo_employees, 0), coalesce(a.vendor_employees, 0)) else 0 end
            as zoominfo_employee_match,
        case when w.sfdc_duns_and_bradstreet_domain_match then a.duns_and_bradstreet_employees else 0 end as duns_and_bradstreet_employee_match,
        case when w.sfdc_crunchbase_domain_match then crunchbase_employees_clean else 0 end as crunchbase_employee_match,
        coalesce(crunchbase_employees_clean, 0) as cognism_employee_match, --cognism does not have a domain to match
        coalesce(a.revops_employees, 0) as revops_employees_match,
        greatest(
            zoominfo_employee_match,
            duns_and_bradstreet_employee_match,
            cognism_employee_match,
            crunchbase_employee_match,
            revops_employees_match,
            sfdc_admin_employee_match
        ) as num_employees_enriched

    from {{ ref('stg_salesforce_deel__accounts') }} as a
        left join {{ ref('int_account_enrichment_website_clean_up') }} as w
            on a.account_id = w.account_id
),

final as (
    select
        account_id,
        num_employees_enriched
    from employee_clean_up
)

select * from final
