-- dim_deel_employees_hris_cleaned.sql 

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with workers_info as (
    select
        *
        exclude (slack_user_id)
        replace (
            contract_start_date::date as contract_start_date,
            contract_created_at::date as contract_created_at,
            trim(job_title) as job_title
        )
        rename (
            preferred_full_name as preferred_name,
            worker_status as detailed_status,
            seniority as seniority_level,
            nationality_country_code as nationality,
            start_date as worker_start_date
        )
        ,

        coalesce(direct_reports_count, 0) as count_direct_reports

    from
        {{ source('ddd_people', 'dim_workers_source') }}

    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

contracts_info as (
    select *
    from
        {{ ref('dim_deel_contracts') }}
),

tax_info as (
    select * from {{ ref('dim_deel_workers_tax_info') }}
),

terminations as (
    select
        *
        rename (
            termination_end_date as end_date
        )
    from {{ ref('dim_terminations') }}
),

org_structure as ( -- Get Org Chart fields from HRIS for Deelers
    select * from {{ ref('dim_deel_org_structure') }}
),

variable_compensation as ( -- CTE to build variable compensation base for Deelers, includes all var comp types
    select *
    from {{ ref('dim_deel_variable_compensation') }}
),

countries as ( -- Get informations about country codes and their region and tier
    select
        alpha_2 as country_code,
        case
            when webflow_name = 'The United States of America' then 'United States'
            else trim(webflow_name)
        end
            as country_name,
        deel_region,
        sub_region,
        region_tier
    from {{ ref('dim_country') }}
),

salesforce as ( -- Get information regarding Salesforce users
    select
        user_id as sfdc_user_id,
        email,
        segment as user_sales_segment,
        sales_lead as sfdc_sales_lead,
        region,
        sub_region,
        'Sales ' || sub_region as sfdc_team,
        products as sfdc_products
    from {{ ref('salesforce_users') }}
    qualify row_number() over (partition by email order by user_last_modified_at desc) = 1
),

managers_base as ( -- Temporary manager source
    select
        hp.worker_id,
        hp.preferred_name,
        manager_information.preferred_first_name as manager_first_name,
        manager_information.preferred_last_name as manager_last_name,
        manager_information.preferred_name as manager_preferred_name,
        manager_information.work_email as manager_work_email,
        manager_information.worker_id as manager_worker_id

    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as manager_information
            on hps.direct_manager_id = manager_information.hris_profile_id
    where hp.organization_id = 3536
),

-- managers_base as ( -- CTE to get information related to managers to be used as a base to other CTEs
--     select
--         worker_id,
--         preferred_name,
--         manager_preferred_name,
--         manager_first_name,
--         manager_last_name,
--         manager_work_email,
--         manager_worker_id
--     from workers_info
-- ),


managers_multilayers as ( -- CTE to get information about the 1st manager all the way up to the CEO
    select
        m1.worker_id,
        m1.preferred_name,
        m1.manager_preferred_name,
        {%- for i in range(2,11) %}
            m{{ i }}.manager_preferred_name as manager_level_{{ i }},
        {%- endfor %}
        {%- for i in range(2,11) %}
            m{{ i }}.manager_work_email as manager_level_{{ i }}_email,
        {%- endfor %}

        concat(
            m1.manager_preferred_name
            {%- for i in range(2,11) %}
                , case when manager_level_{{ i }} is not null then concat(' / ', manager_level_{{ i }}) else '' end --noqa
            {%- endfor %}
        ) as manager_route,

        concat(
            m1.manager_work_email
            {%- for i in range(2,11) %}
                , case when manager_level_{{ i }}_email is not null then concat(' / ', manager_level_{{ i }}_email) else '' end --noqa
            {%- endfor %}
        ) as manager_email_route

    from
        managers_base as m1
        {%- for i in range(2,11) %}
            left join managers_base as m{{ i }}
                on m{{ i-1 }}.manager_worker_id = m{{ i }}.worker_id
        {%- endfor %}
),

costs_rates as (
    select
        country_code,
        flc_multiplier as worker_flc_multiplier,
        estimated_employer_payroll_cost,
        coalesce(annual_benefits_plan_cost_usd, 0) as annual_benefits_plan_cost_usd
    from {{ ref('dim_country_cost_grid') }}
),

slack_data as ( -- Get Slack data regarding workers
    select distinct
        slack_user_id,
        work_email
    from {{ ref('stg_slack_deel__analytics_members') }}
    qualify row_number() over (partition by work_email order by user_claimed_at desc) = 1 -- get only the last claimed user of a given email
),

recruiting_department_mapping as ( -- Gets the HC planning group that the recruiting team uses
    select distinct
        os.worker_id,
        trim(split_part(os.department_route, '/', -1)) as final_layer,
        hc.hc_planning_group
    from org_structure as os
        left join {{ ref ('hc_planning_grouping') }} as hc
            on final_layer = hc.department_route_final_layer
),

country_tiers as (
    select * from
        {{ ref('dim_country_tiers') }}
),

job_profiles as (
    select
        wi.worker_id,
        max(coalesce(cr.job_profile, ljp.job_profile)) as job_profile,
        max(cr.job_level) as job_level
    from workers_info as wi
        left join countries as coc
            on wi.contract_country_code = coc.country_code
        left join country_tiers as ct
            on coc.country_name = ct.country
        left join org_structure as org
            on wi.worker_id = org.worker_id
        left join {{ ref('dim_compensation_ranges') }} as cr
            on
                ct.tier = cr.country_tier
                and wi.job_title = cr.job_title
                and org.department_top_level = cr.department
        left join {{ ref('dim_legacy_job_profiles') }} as ljp
            on wi.job_title = ljp.legacy_job_title
    group by all
),

additional_info as (
    select
        wi.contract_id,
        coalesce(c.data['additionalInfo']['gender'], c2.data['additionalInfo']['gender'])::text as gender,
        coalesce(
            c.data['additionalInfo']['socialSecurity']::text,
            c2.data['additionalInfo']['socialSecurity']::text,
            p.company_data['personal']['ssn']::text
        ) as ssn,
        p.company_tax_id,
        p.company_data['invoice']['vatId']::varchar as company_vat_id
    from
        {{ ref('stg_deel_public__contract') }} as c
        inner join workers_info as wi on c.contract_oid = wi.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__contract') }} as c2 on ec.employee_contract_id = c2.contract_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
),

job_changes as (
    select
        wi.worker_id,
        s.changed_at as role_change_date

    from {{ ref('fact_worker_change_logs_source') }} as s
        inner join workers_info as wi
            on s.deel_people_id = wi.deel_people_id
    where
        s.field_name = 'Job Title'
        and coalesce(s.old_value, '') != ''
    qualify row_number() over (partition by wi.worker_id order by s.changed_at desc) = 1
),

consolidated_comp_source as (
    select
        worker_id,
        compensation_mid_value,
        commission_split_percentage,
        equity_level,
        current_equity_target,
        job_level,
        job_level_description,
        job_level_number,
        job_profile_mapping,
        eeo_category
    from {{ ref('dim_deel__consolidated_comp') }}
),

hris_profiles as (
    select
        hris_profile_id,
        worker_id
    from {{ ref('stg_deel_public__hris_profiles') }}
    where organization_id = 3536
),

probation_periods as (
    select
        contract_oid,
        eor_probation_period
    from {{ ref('dim_eor_contracts') }}
),

prp_cases as (
    select
        worker_id,
        (case_type = 'Policy Violation' or case_type = 'Workplace Conflict') and case_status = 'Open' as has_open_investigation,
        case_type = 'Performance > PIP' and case_status = 'Open' as is_currently_on_pip,
        coalesce(case_type = 'Performance > PIP' and datediff(month, prp_closed_date, current_date) <= 6, false) as had_pip_in_last_6_months
    from {{ ref('fact_prp_case_logs') }}
    qualify row_number() over (partition by worker_id order by decode(case_status, 'Open', 1, 'Closed', 2, 'On Hold', 3) asc) = 1
),

last_2_pmc_scores as (
    select distinct
        pmc.worker_id,
        iff(min(pmc.calibrated_score) over (partition by pmc.worker_id) <= 2, true, false) as has_received_1_or_2
    from {{ ref('stg_employees__pmc_calibration_scores') }} as pmc
    where pmc.cycle in (
        select distinct s.cycle
        from {{ ref('stg_employees__pmc_calibration_scores') }} as s
        order by concat(regexp_substr(s.cycle, '\\b\\d{4}'), regexp_substr(s.cycle, 'Q(\\d)', 1, 1, 'e', 1))::number desc -- will get the reviews in the XY format, where X is the year and Y is the quarter number
        limit 2 -- returns just the last 2 pmc cycles
    )
),

workers_terminations as (
    select
        worker_id,
        work_email,
        team_member_full_name,
        termination_date,
        status,
        iff(status in ('Open', 'HRBP'), true, false) as has_open_termination
    from {{ ref('fact_workers_terminations') }}
    where team_member_full_name != 'Noor Hayati binti Jimadi' --hotfix for duplicated Jira ticket. Will be removed after the ticket is fixed
    qualify row_number() over (partition by team_member_full_name, worker_id, work_email order by termination_date desc) = 1 -- only gets the last entry
),

custom_fields_expanded as (
    select
        s.worker_id,
        f.key,
        replace(f.value, '"', '') as cleaned_value
    from
        {{ source('ddd_people', 'dim_workers_source') }} as s,
        lateral flatten(input => (s.custom_fields)) as f

    where s.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

custom_fields as (
    select
        cfe.worker_id,
        cfe.key,
        cfe.cleaned_value,
        cf.name as field_name

    from custom_fields_expanded as cfe
        inner join {{ ref('stg_deel_public__custom_fields') }} as cf
            on cfe.key = cf.custom_field_id
),

pivoted_custom_field as (
    select *
    from custom_fields
        pivot (max(cleaned_value) for field_name in (any order by field_name))
),

final_custom_fields as (
    select
        worker_id,
        max("'Acquired Org'") as acquired_org,
        max("'Dietary restrictions'") as dietary_restrictions,
        max("'T-shirt size (unisex)'") as tshirt_size,
        max("'Language(s)'") as language,
        max("'Visa Type'") as visa_type,
        max("'Visa Expiration'") as visa_expiration_date,
        max("'Traveler Information: Passport Number'") as passport_number,
        max("'Traveler Information: Passport Issuing Country'") as passport_issuing_country,
        max("'Accredited Investor?'") as is_accredited_investor,
        max("'Region'") as region,
        max("'Original Start Date'") as original_start_date,
        max("'Job Profile'") as job_profile,
        max("'Team'") as team,
        max("'Sales Product Line'") as sales_product_line,
        max("'Sales Region'") as sales_region,
        max("'Sales Segment'") as sales_segment,
        max("'Sales SubRegion'") as sales_subregion,
        max("'ATS request number'") as ats_request_number,
        max("'Referred by'") as referred_by,
        max("'Rehire?'") as is_rehire,
        max("'Source ATS'") as source_ats,
        max("'On Visa'") as is_on_visa,
        max("'Sponsored By Deel'")::boolean as is_sponsored_by_deel,
        max("'Hybrid?'")::boolean as is_hybrid
    from pivoted_custom_field
    group by all
),

final as (
    select
        -- ## employment and identification ##
        wi.hris_employment_id,
        wi.worker_id,
        wi.external_id,
        wi.deel_people_id,
        hp.hris_profile_id,
        sf.sfdc_user_id,
        sd.slack_user_id,

        -- ## contract and status ##
        wi.contract_id,
        wi.contract_status,
        case when ci.contract_type_main = 'ic' then 'contractor' else 'fte' end as type,
        wi.contract_type,
        ci.contract_type_main,
        wi.detailed_status,
        case
            when ci.contract_type_main = 'cmod' then 'terminated'
            when wi.worker_start_date > current_date then 'future start'
            when
                wi.worker_start_date <= current_date and coalesce(coalesce(ci.actual_end_date, t.end_date) > current_date, true)
                then 'active'
            else 'terminated'
        end as worker_status,

        -- # hardcoded termination end dates for CMOD workers. Dates provided by Ohad Ivry
        case
            when wi.contract_id = '3pzk5p8' then '2025-05-31'
            when wi.contract_id = 'mz9p5xq' then '2025-05-15'
            when wi.contract_id = '3npj6ew' then '2025-05-30'
            when wi.contract_id = 'm4q8ddp' then '2025-05-28'
            when wi.contract_id = 'm67r95k' then '2025-04-30'
            when wi.contract_id = 'mrgk97g' then '2025-02-14'
            else
                coalesce(ci.actual_end_date, t.end_date)
        end as termination_end_date,
        coalesce(t.last_date_of_work, termination_end_date) as last_date_of_work,
        t.termination_impact,
        t.termination_reason,
        t.custom_termination_reason,
        t.termination_type,
        t.is_eligible_for_rehire,
        (coalesce(wi.contract_start_date, wi.worker_start_date) > current_date) as is_future_contract,
        wt.has_open_termination,
        wt.termination_date as requested_termination_end_date,
        wt.status as tr_status,

        -- ## legal entity and company information ##
        wi.legal_entity_id,
        le.name as legal_entity_name,
        wi.group_id,
        wi.group_name,
        ai.company_tax_id,
        ai.company_vat_id,
        fcf.acquired_org::text as acquired_org,
        ddl.control_mapping as business_control,

        -- ## personal information ##
        wi.preferred_first_name,
        wi.preferred_last_name,
        wi.preferred_name,
        wi.legal_first_name,
        wi.legal_middle_name,
        wi.legal_last_name,
        wi.date_of_birth,
        to_char(wi.date_of_birth, 'MM-DD') as birthday,
        case
            when year(wi.date_of_birth) between 2009 and 2025 then 'Alpha'
            when year(wi.date_of_birth) between 1997 and 2008 then 'Gen Z'
            when year(wi.date_of_birth) between 1981 and 1996 then 'Millenials (Gen Y)'
            when year(wi.date_of_birth) between 1965 and 1980 then 'Gen X'
            when year(wi.date_of_birth) between 1946 and 1964 then 'Boomers'
            when year(wi.date_of_birth) between 1928 and 1945 then 'Silent'
        end as generation_bucket,
        coalesce(wi.gender, ai.gender) as gender,
        wi.nationality,
        wi.ethnicity,
        fcf.dietary_restrictions::text as dietary_restrictions,
        fcf.tshirt_size::text as tshirt_size,
        fcf.language::text as language,
        fcf.is_on_visa::boolean as is_on_visa,
        fcf.visa_type::text as visa_type,
        fcf.visa_expiration_date::text as visa_expiration_date,
        fcf.passport_number::text as passport_number,
        fcf.passport_issuing_country::text as passport_issuing_country,
        coalesce(fcf.is_accredited_investor, false) as is_accredited_investor,

        -- ## contact information ##
        wi.work_email,
        wi.personal_email,
        wi.phone_number,

        -- ## address information ##
        wi.full_address,
        wi.full_postal_address,
        wi.full_contract_address,
        wi.street,
        wi.city,
        wi.state_province,
        wi.zip_code,
        wi.residence_country_code,
        co.country_name as residence_country,
        co.deel_region as residence_deel_region,
        co.sub_region as residence_deel_sub_region,
        fcf.region::text as region,
        wi.contract_country_code,
        coc.country_name as contract_country,
        coc.deel_region as contract_deel_region,
        coc.sub_region as contract_deel_sub_region,
        ct.tier::int as country_tier,
        coc.region_tier as region_tier,

        -- ## employment dates and tenure ##
        fcf.original_start_date::text as original_start_date,
        wi.worker_start_date,
        wi.contract_start_date,
        wi.contract_created_at,
        pp.eor_probation_period,
        wi.tenure_days,
        wi.tenure_months,
        wi.tenure_years,
        case
            when wi.tenure_months <= 5 then '0-5 Months'
            when wi.tenure_months >= 6 and wi.tenure_months <= 11 then '6-11 Months'
            when wi.tenure_months >= 12 and wi.tenure_months <= 24 then '1-2 Years'
            when wi.tenure_months >= 25 then '2+ Years'
        end as tenure_tier,

        -- ## role and job information ##
        wi.job_title,
        coalesce(fcf.job_profile::text, jp.job_profile, cs.job_profile_mapping) as job_profile,
        coalesce(cs.job_level, jp.job_level) as job_level,
        case
            when coalesce(cs.job_level, jp.job_level) like 'E%' then 'Executive'
            when coalesce(cs.job_level, jp.job_level) like 'PM%' then 'People Manager'
            when coalesce(cs.job_level, jp.job_level) like 'S%' then 'Support'
            when coalesce(cs.job_level, jp.job_level) like 'TM%' then 'Technical People Manager'
            when coalesce(cs.job_level, jp.job_level) like any ('P%', 'T%') then 'Individual Contributor'
        end as job_level_group,
        cs.job_level_number,
        cs.job_level_description,
        wi.seniority_level,
        jc.role_change_date,
        case
            when wi.contract_start_date > current_date or wi.contract_start_date is null then 0
            when
                termination_end_date is null
                or termination_end_date > current_date
                then datediff(day, coalesce(jc.role_change_date, wi.contract_start_date), current_date)
            when
                termination_end_date between jc.role_change_date and current_date
                then datediff(day, coalesce(jc.role_change_date, wi.contract_start_date), termination_end_date)
            else wi.tenure_days
        end as days_in_current_role,
        floor(days_in_current_role / 30) as months_in_current_role,
        floor(days_in_current_role / 365) as years_in_current_role,
        case
            when months_in_current_role < 6 then 'Under 6 months'
            when months_in_current_role < 12 then '6-12 months'
            when months_in_current_role < 24 then '1-2 years'
            else 'Over 2 years'
        end as time_in_role_bucket,

        cs.eeo_category,

        -- ## management and reporting ##
        wi.is_manager,
        case
            when coalesce(cs.job_level, jp.job_level) like any ('PM%', 'TM%', 'E%') then true
            when
                contains(wi.job_title, ',')
                and not contains(wi.job_title, acquired_org)
                and not coalesce(cs.job_level, jp.job_level) like any ('P%', 'S%', 'T%')
                then true
            when coalesce(wi.direct_reports_count, 0) > 0 then true
            else false
        end as has_manager_role,
        coalesce(wi.direct_reports_count, 0) as count_direct_reports,
        wi.manager_worker_id,
        wi.manager_preferred_name,
        wi.manager_first_name,
        wi.manager_last_name,
        wi.manager_work_email,
        {%- for i in range(2,11) %}
            mm.manager_level_{{ i }},
        {% endfor %}
        concat(wi.preferred_name, ' / ', coalesce(mm.manager_route, '')) as manager_route_inclusive,
        mm.manager_route,
        mm.manager_email_route,

        -- ## department and organization structure ##
        org.division,
        org.finance_department,
        org.department_route,
        ddl.parent_department,
        org.department,
        org.department_top_level,
        {%- for i in range (2,6) %}
            org.department_tier_{{ i }},
        {%- endfor %}
        rdm.hc_planning_group,
        ddl.hr_business_partner,
        ddl.hrbp_email,
        ddl.dept_head as department_head,
        ddl.finance_department_mapping as sot_finance_department,
        equal_null(lower(ddl.finance_department_mapping), lower(org.finance_department)) as is_correct_finance_department,
        fcf.team::text as team,

        -- ## compensation and benefits ##
        ci.compensation_currency as base_pay_currency,
        ci.compensation_scale as base_pay_scale,
        ci.compensation_rate as base_pay_rate,
        ci.base_annual_compensation,
        ci.estimated_usd_base_annual_compensation,
        cs.compensation_mid_value,
        case when ci.contract_type_main != 'ic' then cr.worker_flc_multiplier else 1 end as flc_multiplier,
        coalesce(vc.target_bonus_annual_amount_estimated_usd, 0)
        + coalesce(vc.target_commission_amount_estimated_usd, 0)
        + coalesce(ci.estimated_usd_base_annual_compensation, 0) as ote_usd,
        case when ci.contract_type_main != 'ic' then cr.annual_benefits_plan_cost_usd else 0 end as annual_benefits_plan_cost,
        round((ote_usd * flc_multiplier + annual_benefits_plan_cost), 2) as annual_worker_cost_usd_estimated,
        round(annual_worker_cost_usd_estimated / 12, 2) as monthly_worker_cost_usd_estimated,
        cs.current_equity_target,

        -- ## bonus ##
        vc.bonus_effective_date,
        vc.bonus_currency,
        vc.bonus_type,
        vc.bonus_frequency,
        vc.target_bonus_amount,
        vc.target_annual_bonus,

        vc.target_bonus_annual_amount_estimated_usd,
        round(div0(vc.target_bonus_annual_amount_estimated_usd, ci.estimated_usd_base_annual_compensation), 2) as target_annual_bonus_pct_base_pay,
        round(
            div0(
                vc.target_bonus_annual_amount_estimated_usd,
                (ci.estimated_usd_base_annual_compensation + vc.target_bonus_annual_amount_estimated_usd)
            ),
            2
        )
            as target_annual_bonus_pct_total_compensation,

        -- ## commission ##
        vc.commission_effective_date,
        vc.commission_currency,
        vc.commission_type,
        vc.commission_frequency,
        vc.on_target_commission,
        vc.target_commission_amount_estimated_usd,
        cs.commission_split_percentage,
        cs.equity_level,

        -- ## salesforce related ##
        (sf.sfdc_user_id is not null) as is_salesforce_user,
        sf.sfdc_team,
        sf.sfdc_products,
        sf.sfdc_sales_lead,
        sf.region as salesforce_region,
        sf.sub_region as salesforce_sub_region,
        sf.user_sales_segment,

        -- ## sales related (general) ##
        fcf.sales_product_line::text as sales_product_line,
        fcf.sales_region::text as sales_region,
        fcf.sales_segment::text as sales_segment,
        fcf.sales_subregion::text as sales_subregion,
        -- fcf.sales_team::text as sales_team,

        -- ## miscellaneous / other ##
        wi.timezone,
        fcf.ats_request_number::text as ats_request_number,
        fcf.referred_by::text as referred_by,
        coalesce(fcf.is_rehire::text = 'Yes', false) as is_rehire,
        fcf.source_ats::text as source_ats,
        coalesce(fcf.is_sponsored_by_deel::boolean, false) as is_sponsored_by_deel,
        coalesce(fcf.is_hybrid::boolean, false) as is_hybrid,
        case
            when ti.tax_doc_name is not null then ti.tax_doc_name
            when passport_number is not null and ci.contract_type_main != 'ic' then 'Passport Number'
        end as tax_doc_name,
        case
            when ti.tax_doc_number is not null then ti.tax_doc_number
            when passport_number is not null and ci.contract_type_main != 'ic' then passport_number
        end as tax_doc_number,
        ai.ssn,
        coalesce(pc.has_open_investigation, false) as has_open_investigation,
        coalesce(pc.is_currently_on_pip, false) as is_currently_on_pip,
        coalesce(pc.had_pip_in_last_6_months, false) as had_pip_in_last_6_months,
        coalesce(ps.has_received_1_or_2, false) as has_received_1_or_2,
        not (
            coalesce(pc.has_open_investigation, false)
            or coalesce(pc.is_currently_on_pip, false)
            or coalesce(pc.had_pip_in_last_6_months, false)
            or coalesce(ps.has_received_1_or_2, false)
            or last_date_of_work is not null
        ) and months_in_current_role >= iff(wi.is_manager, 18, 12) as is_eligible_mobility,

        current_timestamp as loaded_at

    from workers_info as wi
        left join contracts_info as ci
            on wi.contract_id = ci.contract_id
        left join terminations as t
            on wi.contract_id = t.contract_id
        left join org_structure as org
            on wi.worker_id = org.worker_id
        left join countries as coc
            on wi.contract_country_code = coc.country_code
        left join {{ ref('dim_department_lookup') }} as ddl
            on lower(org.department) = lower(ddl.department_hr)
        left join managers_multilayers as mm
            on wi.worker_id = mm.worker_id
        left join countries as co
            on wi.residence_country_code = co.country_code
        left join slack_data as sd
            on wi.work_email = sd.work_email
        left join variable_compensation as vc
            on wi.contract_id = vc.contract_oid
        left join costs_rates as cr
            on wi.contract_country_code = cr.country_code
        left join recruiting_department_mapping as rdm
            on wi.worker_id = rdm.worker_id
        left join salesforce as sf
            on wi.work_email = sf.email
        left join tax_info as ti
            on wi.contract_id = ti.contract_id
        left join country_tiers as ct
            on coc.country_name = ct.country
        left join job_profiles as jp
            on wi.worker_id = jp.worker_id
        left join additional_info as ai
            on wi.contract_id = ai.contract_id
        left join job_changes as jc
            on wi.worker_id = jc.worker_id
        left join consolidated_comp_source as cs
            on wi.worker_id = cs.worker_id::number
        left join hris_profiles as hp
            on wi.worker_id = hp.worker_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on wi.legal_entity_id = le.public_id
        left join probation_periods as pp
            on wi.contract_id = pp.contract_oid
        left join final_custom_fields as fcf
            on wi.worker_id = fcf.worker_id
        left join prp_cases as pc
            on wi.worker_id = pc.worker_id
        left join last_2_pmc_scores as ps
            on wi.worker_id = ps.worker_id
        left join workers_terminations as wt
            on
                case
                    when wt.work_email is not null then trim(lower(wi.work_email)) = trim(lower(wt.work_email))
                    when wt.worker_id is not null then wi.worker_id = wt.worker_id
                    else trim(lower(wi.preferred_name)) = trim(lower(wt.team_member_full_name))
                end

                and wi.contract_start_date < wt.termination_date -- exclude the terminations when the worker was rehired
    where
        wi.contract_status not in ('cancelled', 'rejected')
        and coalesce(termination_end_date > wi.contract_start_date, true)
        and coalesce(t.custom_termination_reason, '') != 'accepted not started (ans)'
        and wi.hris_employment_id is not null
)


select *
from final
