--int_account_enriched_num_employees.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

{% set tp_sources = ['override','linkedin','zoominfo', 'cognism', 'duns_and_bradstreet','crunchbase','revops','sfdc_admin'] %}

with override_employee_count as (
    select
        override_account_id,
        override_type,
        max_by(cast(replace(override_new_value, ',', '') as string), override_created_at) as override_employee_count,
        true as is_override
    from {{ ref('stg_salesforce_deel__enrichment_override') }}
    where override_type in ('Employee Count')
    group by all
),

cognism_under_management as (
    select
        salesforce_account_id,
        cognism_id,
        account_employee_count
    from {{ ref('base_cognism_account') }}
),


employee_clean_up as (
    select
        a.account_id,
        regexp_replace(split_part(a.sfdc_employees, '-', 1), '[^0-9]') as sfdc_employees_clean,
        replace(split_part(replace(a.crunchbase_employees, '+', ''), '-', 1), 'Nov', 11) as crunchbase_employees_clean,
        coalesce(l.associated_members, 0) as linkedin_employee_match,
        greatest(coalesce(sfdc_employees_clean, 0), coalesce(a.sfdc_2_employees, 0)) as sfdc_admin_employee_match,
        case
            when w.sfdc_zoominfo_domain_match
                then
                    coalesce( --remove linkedin, facebook, gmail, google, instagram, bit.ly, linktr.ee, nowebsite.com, qq.com, na.com
                        case when
                            zi.zoominfo_company_id in (168919661, 433622548, 32394811, 410388666,
                                                       346393175, 535426421, 27902357, 159662254, 352356162, 16400573)
                            then null else zi.zoominfo_employee_number
                    end,
            case when
                a.zoominfo_id in (168919661, 433622548, 32394811, 410388666,
                                  346393175, 535426421, 27902357, 159662254, 352356162, 16400573)
                then null else a.zoominfo_employees end,
                    0
            )
            else 0
        end
            as zoominfo_employee_match,
        case when w.sfdc_duns_and_bradstreet_domain_match then a.duns_and_bradstreet_employees else 0 end as duns_and_bradstreet_employee_match,
        case when w.sfdc_crunchbase_domain_match then coalesce(crunchbase_employees_clean, 0) else 0 end as crunchbase_employee_match,
        coalesce(
            case when cog.cognism_id = '49a0d4d8-c590-3cac-ba6b-4882e7d28b92' then null else cog.account_employee_count end, --remove linkedin matches
            case when a.cognism_id = '49a0d4d8-c590-3cac-ba6b-4882e7d28b92' then null else a.total_workforce end,   --remove linkedin matches
            0
        ) as cognism_employee_match, --cognism does not have a domain to match
        a.revops_employees as revops_employee_match,
        coalesce(try_cast(po.override_employee_count as number), 0) as override_employee_match,
        case
            when override_employee_match > 0 then override_employee_match else
                greatest_ignore_nulls(
                    zoominfo_employee_match,
                    duns_and_bradstreet_employee_match,
                    cognism_employee_match,
                    crunchbase_employee_match,
                    linkedin_employee_match
                )
        end as third_party_num_employees,
        case when third_party_num_employees > 0 then third_party_num_employees else coalesce(revops_employee_match, sfdc_admin_employee_match) end as num_employees_enriched,--revops and sfdc are manual inputs that will only be considered after scanning thirdparty data
        case
            when num_employees_enriched between 1 and 50 then 'SMB1'
            when num_employees_enriched between 51 and 200 then 'SMB2'
            when num_employees_enriched between 201 and 2000 then 'MM'
            when num_employees_enriched > 2000 then 'ENT'
            else 'no_segment_attributed'
        end as sub_segment_enriched,
        case
            when sub_segment_enriched in ('SMB1', 'SMB2') then 'SMB'
            else sub_segment_enriched
        end as segment_enriched,

        case
            when num_employees_enriched = 0 then 'no_source'
            {% for tp_source in tp_sources %}
                when {{ tp_source }}_employee_match = num_employees_enriched
                    then '{{ tp_source }}'
            {% endfor %}
        end
            as num_employees_enriched_source,

        concat(
            {% for tp_source in tp_sources %}
                case
                    when round({{ tp_source }}_employee_match, 0) = 0 then '' else
                        concat('{{ tp_source }}: ', round({{ tp_source }}_employee_match, 0), '; ')
                end
                {% if not loop.last %}, {% endif %}
            {% endfor %}
        ) as num_employees_sources_list

    from {{ ref('stg_salesforce_deel__accounts') }} as a
        left join {{ ref('int_account_enriched_website') }} as w
            on a.account_id = w.account_id
        left join {{ ref('int_linkedin_account') }} as l
            on a.account_id = l.account_id
        left join {{ ref('int_zoominfo_account') }} as zi
            on a.account_id = zi.account_id
        left join cognism_under_management as cog
            on a.account_id = cog.salesforce_account_id
        left join override_employee_count as po
            on a.account_id = po.override_account_id
),

final as (
    select
        account_id,
        num_employees_enriched,
        segment_enriched,
        sub_segment_enriched,
        num_employees_enriched_source,
        num_employees_sources_list
    from employee_clean_up
)

select * from final
