-- dim_deel_employees_hris

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with hris_profiles as ( -- Get spine of all HRIS profile related to Deel Org ID
    select
        hp.hris_profile_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.organization_id,
        hp.slack_user_id,
        hp.address_id,
        hp.worker_id,
        hp.zavvy_company_user_id,

        hp.first_name,
        hp.middle_name,
        hp.last_name,
        hp.preferred_first_name,
        hp.preferred_last_name,
        hp.preferred_name,
        hps.direct_manager_id as manager_hris_profile_id,
        manager_information.preferred_first_name as manager_first_name,
        manager_information.preferred_last_name as manager_last_name,
        manager_information.preferred_name as manager_preferred_name,
        manager_information.work_email as manager_work_email,
        manager_information.worker_id as manager_worker_id,

        hp.date_of_birth,
        hp.country as hp_country,
        hp.nationality,
        hp.state,
        hp.email,
        hp.work_email,
        hp.start_date,
        hp.created_at

    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as manager_information
            on hps.direct_manager_id = manager_information.hris_profile_id
    where hp.organization_id = 3536
),

int_contracts as (
    select
        c.contract_oid,
        max(c.status) as status,
        max(m.is_active_now) as is_active_now
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_contract_milestone_dates') }} as m
            on c.contract_oid = m.contract_oid
    group by 1
),

hris_employees as ( -- Get all HRIS employments for Deel HRIS Profiles + add additional attributes
    select
        he.hris_employment_id,
        he.hris_profile_id,
        he.contract_oid,
        he.team_id,
        he.client_legal_entity_id,
        c.contract_id,

        he.job_title,
        he.name as contract_name,
        he.seniority_level,
        he.hiring_status,
        he.amendment_status,
        he.is_primary,
        he.state as contract_state,
        he.country as contract_country,
        he.start_date as contract_start_date,
        he.completion_date,
        he.created_at as contract_created_at,
        c.contract_type_main,
        int_con.is_active_now as is_contract_active_now,
        int_con.status as contract_status,

        p.phone_number,
        p.timezone,
        p.signature,
        c.data['additionalInfo']['socialSecurity']::text as ssn,
        c.data['additionalInfo']['passportNumber']::text as passport_number,

        a.street,
        coalesce(a.state, a.province) as state_province,
        a.city,
        a.zip,
        a.country,
        concat(
            coalesce(a.street, ''),
            ', ',
            coalesce(a.city, ''),
            ', ',
            coalesce(state_province, ''),
            ', ',
            coalesce(a.zip, ''),
            ', ',
            coalesce(a.country, '')
        ) as full_address,

        le.name as legal_entity_name,

        t.name as people_list_group,

        hp.* exclude hris_profile_id
    from {{ ref('stg_deel_public__hris_employments') }} as he
        inner join hris_profiles as hp
            on he.hris_profile_id = hp.hris_profile_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on he.contract_oid = c.contract_oid
        left join int_contracts as int_con
            on he.contract_oid = int_con.contract_oid
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on hp.address_id = a.address_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on he.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('dim_team') }} as t
            on he.team_id = t.team_id

),

org_structure_base as ( -- The base of org structure, regarding deparments and teams
    select
        hp.hris_profile_id,
        hp.first_name,
        hp.last_name,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Org Department' then ht.hris_team_name end)
            as org_department,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Finance Department' then ht.hris_team_name end)
            as finance_department,
        max(case when ht.hris_team_id = p.hris_team_id then ht.hris_team_name_route end) as department_route,
        trim(split_part(department_route, '/', 1)) as department_top_level, --noqa
        {%- for i in range (2,10) %}
            trim(split_part(department_route, '/', {{ i }})) as department_tier_{{ i }} {%- if not loop.last %}, {%- endif %} --noqa
        {%- endfor %}
    from {{ ref('stg_deel_public__hris_teams') }} as ht
        inner join {{ ref('stg_deel_public__hris_org_structures') }} as org
            on ht.hris_org_structure_id = org.hris_org_structure_id
        left join {{ ref('stg_deel_public__hris_positions') }} as p
            on ht.hris_team_id = p.hris_team_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on p.hris_profile_id = hp.hris_profile_oid
        left join {{ ref('stg_deel_public__hris_teams') }} as parent_ht
            on ht.parent_id = parent_ht.hris_team_id
    where
        org.organization_id = 3536
        and p.hris_position_id is not null
        and (org.org_structure_name = 'Org Department' or org.org_structure_name = 'Finance Department')
    group by all
),

org_structure as ( -- Get Org Chart fields from HRIS for Deelers
    select
        hris_profile_id,
        first_name,
        last_name,
        {%- for i in range (2,10) %}
            department_tier_{{ i }},
        {%- endfor %}
        max(org_department) as org_department,
        max(finance_department) as finance_department,
        max(case when org_department is not null then department_route end) as department_route,
        max(case when org_department is not null then department_top_level end) as department_top_level
    from org_structure_base
    group by all
),

last_hris_compensation as ( -- Get the most recent HRIS compensation record for each Deel HRIS Profile
    select
        hc.hris_compensation_id,
        hc.hris_employment_id,
        hc.rate,
        hc.scale,
        hc.currency,
        hc.compensation_type,
        hc.created_at,
        round(hc.rate / fx_t.fx_rate, 2) as estimated_usd_rate

    from {{ ref('stg_deel_public__hris_compensations') }} as hc
        inner join hris_employees as he
            on hc.hris_employment_id = he.hris_employment_id
        left join {{ ref('int_forex') }} as fx_t
            on hc.currency = fx_t.to_currency and current_date() = fx_t.conversion_date
    where hc.compensation_type = 'MAIN'
    qualify row_number() over (partition by he.hris_employment_id order by hc.created_at desc) = 1
),

hris_terminations as ( -- CTE for Terminations
    select
        t.contract_id,
        t.termination_reason,
        r.name as custom_termination_reason,
        case
            when t.hris_termination_is_voluntary then 'Voluntary'
            when t.hris_termination_is_voluntary = 'False' then 'Involuntary'
            when lower(t.ic_termination_initiated_by_side) = 'client' then 'Involuntary'
            when lower(t.ic_termination_initiated_by_side) = 'contractor' then 'Voluntary'
            when lower(t.termination_type) = 'resignation' then 'Voluntary'
            when lower(t.termination_type) = 'termination' then 'Involuntary'
        end
            as
            termination_type,
        t.hris_termination_additional_details,
        t.termination_impact,
        t.hris_termination_executed_by,
        t.hris_termination_severance_amount,
        t.is_termination_addressable,
        t.is_eligible_for_rehire,
        t.hris_is_eligible_for_rehire,
        t.hris_eligible_for_rehire_reason,
        t.termination_end_date
    from {{ ref('int_contract_terminations') }} as t
        left join {{ ref('dim_custom_termination_reasons') }} as r
            on t.custom_termination_reason_id = r.custom_termination_reason_id
),

custom_fields as ( -- CTE to get custom field data
    select
        cf.hris_profile_id,
        max(case when f.custom_field_id = 310034 then cf.value end) as region,
        max(case when f.custom_field_id = 284999 then cf.value end) as tshirt_size,
        max(case when f.custom_field_id = 256677 then cf.value end) as acquired_org,
        max(case when f.custom_field_id = 284967 then cf.value end) as ats_request_number,
        max(case when f.custom_field_id = 284969 then cf.value end) as source_ats,
        coalesce(max(case when f.custom_field_id = 310351 then cf.value end), false) as is_rehire,
        max(case when f.custom_field_id = 284966 then cf.value end) as referred_by,
        max(case when f.custom_field_id = 312161 then cf.value end) as is_hybrid,
        max(case when f.custom_field_id = 284963 then cf.value end) as dietary_restrictions,
        max(case when f.custom_field_id = 284968 then cf.value end) as language,
        max(case when f.custom_field_id = 320781 then cf.value end) as sales_region,
        max(case when f.custom_field_id = 320782 then cf.value end) as sales_subregion,
        max(case when f.custom_field_id = 320784 then cf.value end) as sales_segment,
        max(case when f.custom_field_id = 320785 then cf.value end) as sales_product_line,
        max(case when f.custom_field_id = 320783 then cf.value end) as sales_team,
        max(case when f.custom_field_id = 330664 then cf.value end) as team_name,
        max(case when f.custom_field_id = 312076 then cf.value end) as original_start_date,
        max(case when f.custom_field_id = 329497 then cf.value end) as visa_type,
        max(case when f.custom_field_id = 329498 then cf.value end) as visa_expiration_date,
        max(case when f.custom_field_id = 329495 then cf.value end)::boolean as is_on_visa,
        max(case when f.custom_field_id = 329496 then cf.value end) as is_sponsored_by_deel

    from {{ ref('stg_deel_public__hris_profile_custom_fields') }} as cf
        left join {{ ref('stg_deel_public__custom_fields') }} as f on cf.custom_field_id = f.custom_field_id
    where
        f.custom_field_id in (
            256677, 284999, 310034, 312161, 284966, 310351, 284969, 284967, 284963, 284968, 320781, 320784, 320785, 320783, 320782,
            330664, 312076, 329497, 329498, 329495, 329496
        )
    group by 1
),

variable_compensation_base as ( -- CTE to build variable compensation base for Deelers, includes all var comp types
    select
        coalesce(hp1.hris_profile_id, hp2.hris_profile_id) as hris_profile_id,
        coalesce(c1.contract_oid, c2.contract_oid) as contract_oid,
        vcws.work_statement_id,
        case when cvc.title = 'Commison' then 'Commission' else cvc.title end as title,
        cvc.type,
        cvc.frequency,
        cvc.compensation_amount,
        cvc.effective_date,
        cvc.currency,
        cvc.status,
        cvc.updated_at
    from {{ ref('stg_deel_public__contract_variable_compensations') }} as cvc
        left join {{ ref('stg_deel_public__variable_compensations_contracts') }} as vcc
            on cvc.variable_compensation_id = vcc.variable_compensation_id
        left join {{ ref('stg_deel_public__contract') }} as c1
            on vcc.contract_id = c1.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp1
            on c1.hris_profile_id = hp1.hris_profile_id

        left join {{ ref('stg_deel_public__variable_compensations_work_statements') }} as vcws
            on cvc.variable_compensation_id = vcws.variable_compensation_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on vcws.work_statement_id = ws.work_statement_id
        left join {{ ref('stg_deel_public__contract') }} as c2
            on ws.contract_id = c2.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp2
            on c2.hris_profile_id = hp2.hris_profile_id
    where (hp1.organization_id = 3536 or hp2.organization_id = 3536) and lower(cvc.status) = 'active'

    union all

    select
        c.hris_profile_id,
        c.contract_oid,
        null as work_statement_id,
        vc.title,
        vc.type,
        vc.timeline as frequency,
        vc.amount as compensation_amount,
        vc.effective_date,
        c.currency,
        e_sow.status, -- the vc status is determined by the SOW status
        vc.updated_at
    from
        {{ ref('stg_deel_eor_experience__variable_compensations') }} as vc
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as e_sow on vc.eor_sow_id = e_sow.eor_sow_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as e_con on e_sow.eor_contract_id = e_con.eor_contract_id
        left join {{ ref('stg_deel_public__contract') }} as c on e_con.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp on c.hris_profile_id = hp.hris_profile_id
    where hp.organization_id = 3536 and lower(e_sow.status) = 'active'
),

bonuses as ( -- CTE to extract out just Bonuses from variable compensation base and apply transformations
    select
        vcb.hris_profile_id,
        vcb.contract_oid,
        vcb.work_statement_id,
        vcb.frequency,
        vcb.status,
        vcb.type,
        vcb.compensation_amount as target_bonus_amount,
        case
            when lower(vcb.frequency) = 'quarterly' then vcb.compensation_amount * 4
            else vcb.compensation_amount
        end as target_bonus_annual_amount,
        vcb.currency,
        round(target_bonus_annual_amount / fx_t.fx_rate, 2) as target_bonus_annual_amount_estimated_usd,
        vcb.effective_date,
        vcb.updated_at
    from variable_compensation_base as vcb
        left join {{ ref('int_forex') }} as fx_t
            on vcb.currency = fx_t.to_currency and current_date() = fx_t.conversion_date
    where lower(vcb.title) = 'bonus' and lower(fx_t.from_currency) = 'usd'
    qualify row_number() over (partition by vcb.contract_oid, vcb.work_statement_id order by vcb.effective_date desc, vcb.updated_at desc) = 1
),

commission as ( -- CTE to extract out just Commissions from variable compensation base and apply transformations
    select
        vcb.hris_profile_id,
        vcb.contract_oid,
        vcb.work_statement_id,
        vcb.frequency,
        vcb.status,
        vcb.type,
        vcb.compensation_amount as target_commission_amount,
        vcb.currency,
        round(target_commission_amount / fx_t.fx_rate, 2) as target_commission_amount_estimated_usd,
        vcb.effective_date,
        vcb.updated_at
    from variable_compensation_base as vcb
        left join {{ ref('int_forex') }} as fx_t
            on vcb.currency = fx_t.to_currency and current_date() = fx_t.conversion_date
    where (lower(vcb.title) = 'commission' or lower(vcb.title) = 'commissions') and lower(fx_t.from_currency) = 'usd'
    qualify row_number() over (partition by vcb.contract_oid, vcb.work_statement_id order by vcb.effective_date desc, vcb.updated_at desc) = 1
),

direct_report_count as ( -- Counts the number of direct reports per Manager
    select
        he.manager_hris_profile_id,
        count(distinct he.hris_profile_id) as count_direct_reports
    from hris_employees as he
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
    where
        he.manager_worker_id is not null
        and he.contract_start_date <= current_date
        and (coalesce(ht.termination_end_date, he.completion_date) is null or coalesce(ht.termination_end_date, he.completion_date) > current_date)
        and he.is_primary = true
    group by all
),

daily_pto_logs as ( -- PTO Logs in 8 week window for each Deel Employee
    select
        profile_id,
        employee_deel_email,
        min(pto_date) as min_pto_date_last_4_weeks,
        max(pto_date) as max_pto_date_last_4_weeks,
        sum(case
            when datediff(day, current_date(), pto_date::date) = 0 then 1
            else 0
        end) as is_on_pto_now
    from {{ ref('int_deel_engage_pto_pto_logs') }}
    where datediff(day, pto_date::date, current_date()) between -28 and 28
    group by all
),

countries as ( -- Get informations about country codes and their region and tier
    select
        alpha_2 as country_code,
        webflow_name as country_name,
        region_tier,
        deel_region,
        sub_region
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
    from {{ ref('stg_salesforce_deel__users') }}
    qualify row_number() over (partition by email order by user_last_modified_at desc) = 1
),

managers_base as ( -- CTE to get information related to managers to be used as a base to other CTEs
    select
        he.worker_id,
        he.preferred_name,
        drc.count_direct_reports,
        he.manager_preferred_name,
        he.manager_first_name,
        he.manager_last_name,
        he.manager_work_email,
        he.manager_worker_id
    from hris_employees as he
        left join direct_report_count as drc
            on he.hris_profile_id = drc.manager_hris_profile_id
    where he.is_primary = true

),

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
        managers_base as m1 --noqa
        {%- for i in range(2,11) %} --noqa
            left join managers_base as m{{ i }} --noqa
                on m{{ i-1 }}.manager_worker_id = m{{ i }}.worker_id --noqa
        {%- endfor %} --noqa
),

employment_terms_base as ( -- Get information in amendment/work statement/employment terms level
    select
        employment_terms_id,
        work_statement_id,
        contract_id,
        contract_oid,
        team_id,
        contract_type,
        contract_type_main,
        employment_term_status,
        job_title,
        job_title_clean,
        seniority_level_clean,
        scope,
        state as et_state,
        country as et_country,
        compensation_scale,
        compensation_currency,
        compensation_rate,
        annualized_compensation_estimated,
        compensation_rate_usd,
        annualized_compensation_estimated_usd,
        annualized_earnings,
        annualized_earnings_usd,
        is_active_employment_term,
        is_missing_contract,
        expected_end_date,
        actual_end_date,
        end_date,
        employment_term_effective_date,
        min(employment_term_effective_date) as effective_from

    from {{ ref('int_employment_terms') }}
    where
        organization_id = 3536
        and employment_term_effective_date <= current_date
    group by all
    qualify row_number() over (partition by contract_id, effective_from order by is_active_employment_term desc) = 1

),

costs_rates as (
    select
        country_code,
        flc_multiplier as worker_flc_multiplier,
        estimated_employer_payroll_cost,
        annual_benefits_plan_cost_usd
    from {{ ref('dim_country_cost_grid') }}
),

employment_terms_active_effective_from as ( -- CTE to emulate scd from employment terms
    select
        contract_id,
        max(effective_from) as max_effective_from
    from employment_terms_base
    where is_active_employment_term = true
    group by all
),

employment_terms as ( -- CTE to bring all information about employment terms together
    select
        base.work_statement_id,
        base.employment_terms_id,
        base.contract_id,
        base.contract_oid,
        base.team_id,
        base.contract_type,
        base.contract_type_main,
        base.employment_term_status,
        base.job_title,
        base.job_title_clean,
        base.seniority_level_clean,
        base.scope,
        base.et_state,
        base.et_country,
        base.compensation_scale,
        base.compensation_currency,
        base.compensation_rate,
        base.annualized_compensation_estimated,
        base.compensation_rate_usd,
        base.annualized_compensation_estimated_usd,
        base.annualized_earnings,
        base.annualized_earnings_usd,
        base.is_active_employment_term,
        base.is_missing_contract,
        base.expected_end_date,
        base.actual_end_date,
        base.end_date,
        base.employment_term_effective_date,
        base.effective_from,
        case
            when base.is_active_employment_term then null
            else
                lag(base.effective_from) over (partition by base.contract_id order by base.effective_from desc) - interval '1 day'
        end as effective_to,
        row_number() over (partition by base.contract_oid order by coalesce(base.effective_from, current_date) desc) = 1 as is_last_amendment
    from employment_terms_base as base
        left join employment_terms_active_effective_from as aef
            on base.contract_id = aef.contract_id
    where base.effective_from <= aef.max_effective_from
),

esg_base as ( -- CTE to be used as a base for ESG data
    select
        pd.hris_profile_demographics_id,
        pd.hris_profile_id,
        pdo.demographic_option_type,
        pdo.name
    from {{ ref('stg_deel_public__new_hris_profile_demographics') }} as pd
        left join {{ ref('stg_deel_public__hris_profile_demographic_options') }} as pdo
            on pd.hris_profile_demographic_option_id = pdo.hris_profile_demographic_option_id
),

esg as ( -- CTE to bring all information about ESG
    select
        hris_profile_id,
        max(case when demographic_option_type = 'GENDER' then name end) as gender,
        max(case when demographic_option_type = 'ETHNICITY' then name end) as ethnicity,
        max(case when demographic_option_type = 'PRONOUNS' then name end) as pronouns,
        max(case when demographic_option_type = 'DISABILITY_STATUS' then name end) as disability_status,
        max(case when demographic_option_type = 'NEURODIVERSITY' then name end) as neurodiversity,
        max(case when demographic_option_type = 'RELIGIOUS_BELIEFS' then name end) as religious_beliefs,
        max(case when demographic_option_type = 'VETERAN_STATUS' then name end) as veteran_status,
        max(case when demographic_option_type = 'SEXUAL_ORIENTATION' then name end) as sexual_orientation

    from esg_base
    where
        hris_profile_id in (
            select distinct a.hris_profile_id from hris_employees as a
        )
    group by all
),

nationalities as ( -- CTE to bring information about Deelers' nationalities
    select
        hris_profile_id,
        code,
        created_at
    from {{ ref('stg_deel_public__hris_profile_nationalities') }}
    where
        hris_profile_id in (
            select distinct a.hris_profile_id from hris_employees as a
        )
    qualify row_number() over (partition by hris_profile_id order by created_at desc) = 1 -- gets the most recent nationality entry
),

hris_address as ( -- CTE to bring information about Deelers' addresses
    select
        hpa.hris_profile_id,
        a.street,
        coalesce(a.state, a.province) as state_province,
        a.city,
        a.zip,
        a.country,
        concat(
            a.street, ', ', a.city, ', ', state_province, ', ', a.zip, ', ', a.country
        ) as full_address
    from {{ ref('stg_deel_public__hris_profile_addresses') }} as hpa
        left join {{ ref('stg_deel_public__addresses') }} as a
            on hpa.address_id = a.address_id
    where
        hpa.hris_profile_id in (
            select distinct h.hris_profile_id from hris_employees as h
        )
    qualify row_number() over (partition by hpa.hris_profile_id order by hpa.created_at desc) = 1 -- gets the most recent address entry
),

immigration_wallet as ( -- CTE to get additional visa data from immigration wallets
    select
        cd.contract_oid,
        cd.expiry_date as visa_expiration_date,
        coalesce(lower(cd.sponsored_by) = 'deel', false) as is_sponsored_by_deel,
        d.document_type_name as visa_type,
        true as is_on_visa
    from {{ ref('fact_mobility_contract_documents') }} as cd
        left join {{ ref('stg_deel_mobility__document_types') }} as d
            on cd.document_type_id = d.document_type_id
    where
        cd.contract_oid in (
            select distinct a.contract_oid from hris_employees as a
        )
    qualify row_number() over (partition by cd.contract_oid order by cd.expiry_date desc) = 1

),

slack_data as ( -- Get Slack data regarding workers
    select distinct
        slack_user_id,
        work_email
    from {{ ref('stg_slack_deel__analytics_members') }}
    qualify row_number() over (partition by work_email order by user_claimed_at desc) = 1 -- get only the last claimed user of a given email
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['he.worker_id','he.contract_oid','et.employment_terms_id','et.work_statement_id'] ) }}
            as deel_workers_hris_id,
        he.hris_profile_id,
        he.hris_employment_id,
        he.client_legal_entity_id,
        he.team_id,
        he.contract_oid,
        he.contract_id,
        he.contract_status,
        he.is_primary,
        he.worker_id,
        sf.sfdc_user_id,
        sf.region as salesforce_region,
        sf.sub_region as salesforce_sub_region,
        sf.user_sales_segment,
        (sf.sfdc_user_id is not null) as is_salesforce_user,
        he.preferred_first_name,
        he.preferred_last_name,
        he.preferred_name,
        he.first_name as legal_first_name,
        he.middle_name as legal_middle_name,
        he.last_name as legal_last_name,
        he.work_email,
        null as invite_email,
        he.email as personal_email,
        sd.slack_user_id,
        manager_sd.slack_user_id as manager_slack_user_id,
        he.phone_number,
        he.date_of_birth,
        to_char(he.date_of_birth, 'MM-DD') as birthday,
        he.ssn,
        he.passport_number,
        ha.full_address,
        ha.zip as zip_code,
        ha.street,
        ha.state_province,
        ha.city,
        ha.country as residence_country_code,
        case
            when co.country_name = 'The United States of America' then 'United States'
            else co.country_name
        end
            as residence_country,
        he.contract_country as contract_country_code,
        case
            when coc.country_name = 'The United States of America' then 'United States'
            else coc.country_name
        end
            as contract_country,
        coc.region_tier as region_tier,
        coc.deel_region as region,
        coc.sub_region,
        null as year_end_compensation_increase_pct,
        lhc.currency as base_pay_currency,
        lhc.scale as base_pay_scale,
        lhc.rate as base_pay_rate,
        case
            when lhc.scale = 'annual' then lhc.rate
            when lhc.scale = 'monthly' then lhc.rate * 12
            when (lhc.scale = 'biweekly') then round(52.143 / 2 * lhc.rate, 2) --1y= 52.143 weeks x 2 (copied from int_employment_terms)
            when lhc.scale = 'semimonthly' then lhc.rate * 24
            when lhc.scale = 'daily' then round(260 * lhc.rate, 2) --1y= 260 working days excluding public holidays (copied from int_employment_terms)
            when lhc.scale = 'weekly' then round(52.143 * lhc.rate, 2) --1y= 52.143 weeks (copied from int_employment_terms)
        end as base_annual_compensation,
        case
            when lhc.scale = 'annual' then lhc.estimated_usd_rate
            when lhc.scale = 'monthly' then lhc.estimated_usd_rate * 12
            when (lhc.scale = 'biweekly') then round(52.143 / 2 * lhc.estimated_usd_rate, 2) --1y= 52.143 weeks x 2 (copied from int_employment_terms)
            when lhc.scale = 'semimonthly' then lhc.estimated_usd_rate * 24
            when lhc.scale = 'daily' then round(260 * lhc.estimated_usd_rate, 2) --1y= 260 working days excluding public holidays (copied from int_employment_terms)
            when lhc.scale = 'weekly' then round(52.143 * lhc.estimated_usd_rate, 2) --1y= 52.143 weeks (copied from int_employment_terms)
        end as estimated_usd_base_annual_compensation,
        bonus.effective_date as bonus_effective_date,
        bonus.currency as bonus_currency,
        bonus.type as bonus_type,
        bonus.frequency as bonus_frequency,
        bonus.target_bonus_amount,
        bonus.target_bonus_annual_amount as target_annual_bonus,
        bonus.target_bonus_annual_amount_estimated_usd,
        round(div0(bonus.target_bonus_annual_amount, base_annual_compensation), 2) as target_annual_bonus_pct_base_pay,
        round(div0(bonus.target_bonus_annual_amount, (base_annual_compensation + bonus.target_bonus_annual_amount)), 2)
            as target_annual_bonus_pct_total_compensation,
        commission.effective_date as commission_effective_date,
        commission.currency as commission_currency,
        commission.type as commission_type,
        commission.frequency as commission_frequency,
        commission.target_commission_amount as on_target_commission,
        commission.target_commission_amount_estimated_usd,
        -- round(div0(commission.target_commission_amount, et.annualized_compensation_estimated), 2) as commission_pct_base_pay, 
        -- round(div0(commission.target_commission_amount, (et.annualized_compensation_estimated + commission.target_commission_amount)), 2) as commission_pct_ote, 
        -- coalesce(commission.target_commission_amount,0) + coalesce(et.annualized_compensation_estimated,0) + coalesce(bonus.target_bonus_annual_amount,0) as total_cash_compensation, 
        null as offer_accepted_date,
        he.start_date,
        he.contract_start_date,
        cf.original_start_date,
        he.completion_date,
        case
            when he.hiring_status in ('pending_invite', 'onboarding_overdue', 'active', 'offboarding') then 'active'
            when he.hiring_status in ('draft', 'invited', 'onboarding', 'onboarding_at_risk', 'onboarded', 'quote_requires_changes') then 'onboarding'
            when he.hiring_status in ('inactive') then 'terminated'
            else he.hiring_status
        end as status,
        he.hiring_status as detailed_status,
        coalesce(
            he.contract_start_date <= current_date
            and (
                coalesce(ht.termination_end_date, he.completion_date) is null or coalesce(ht.termination_end_date, he.completion_date) >= current_date
            ), false
        ) as is_worker_active_today_contract,
        he.is_contract_active_now,
        case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end as tenure_days,
        case
            when he.contract_start_date > current_date or he.contract_start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.contract_start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.contract_start_date, ht.termination_end_date)
        end as contract_tenure_days,
        floor((case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end) / 30) as tenure_months,
        floor((case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end) / 365) as tenure_years,
        case
            when tenure_months <= 5 then '0-5 Months'
            when tenure_months >= 6 and tenure_months <= 11 then '6-11 Months'
            when tenure_months >= 12 and tenure_months <= 24 then '1-2 Years'
            when tenure_months >= 25 then '2+ Years'
        end as tenure_tier,
        he.contract_type_main,
        case when he.contract_type_main = 'ic' then 'contractor' else 'fte' end as type,
        null as overtime_exemption,
        ddl.parent_department,
        org.org_department as department,
        org.finance_department,
        org.department_top_level,
        org.department_route,
        {%- for i in range (2,10) %}
            org.department_tier_{{ i }},
        {%- endfor %}
        ddl.control_mapping as business_control,
        ddl.hr_business_partner,
        ddl.hrbp_email,
        ddl.dept_head,
        ddl.finance_department_mapping as sot_finance_department,
        lower(ddl.finance_department_mapping) = lower(org.finance_department) as is_correct_finance_department,
        cf.team_name,
        he.people_list_group,
        sf.sfdc_team,
        sf.sfdc_products,
        sf.sfdc_sales_lead,
        coalesce(drc.count_direct_reports >= 1, false) as is_manager,
        drc.count_direct_reports,
        he.manager_hris_profile_id,
        he.manager_preferred_name,
        he.manager_first_name,
        he.manager_last_name,
        he.manager_work_email,
        he.manager_worker_id,
        {%- for i in range(2,11) %}
            mm.manager_level_{{ i }},
        {% endfor %}
        mm.manager_route,
        mm.manager_email_route,
        cf.sales_region,
        cf.sales_subregion,
        cf.sales_segment,
        cf.sales_product_line,
        cf.sales_team,
        he.seniority_level,
        coalesce(et.job_title, he.job_title) as job_title,
        null as location,
        null as duties,
        null as weekly_hours,
        ht.is_termination_addressable,
        ht.termination_reason,
        ht.custom_termination_reason,
        ht.termination_end_date,
        ht.termination_type,
        ht.hris_termination_additional_details,
        ht.termination_impact,
        ht.hris_termination_executed_by,
        ht.hris_termination_severance_amount,
        ht.hris_eligible_for_rehire_reason,
        ht.is_eligible_for_rehire,
        he.legal_entity_name,
        n.code as nationality,
        null as eeo_reporting_classification,
        null as options_holder_type,
        he.timezone,
        cf.acquired_org,
        -- cf.region,
        cf.tshirt_size,
        cf.ats_request_number,
        cf.source_ats,
        cf.is_rehire,
        cf.referred_by,
        cf.is_hybrid,
        cf.dietary_restrictions,
        cf.language,
        coalesce(cf.visa_type, iw.visa_type) as visa_type,
        coalesce(cf.visa_expiration_date, iw.visa_expiration_date) as visa_expiration_date,
        coalesce(cf.is_on_visa, iw.is_on_visa, false) as is_on_visa,
        coalesce(cf.is_sponsored_by_deel, iw.is_sponsored_by_deel)::boolean as is_sponsored_by_deel,

        -- PTO Log Fields from Deel Time Off Plugin in Slack
        daily_pto_logs.min_pto_date_last_4_weeks,
        daily_pto_logs.max_pto_date_last_4_weeks,
        coalesce(daily_pto_logs.is_on_pto_now = 1, false) as is_on_pto_now,
        coalesce(daily_pto_logs.min_pto_date_last_4_weeks < current_date, false) as was_on_pto_in_past_4_weeks,
        coalesce(daily_pto_logs.max_pto_date_last_4_weeks > current_date, false) as has_pto_in_next_4_weeks,

        -- Employment Terms
        et.employment_terms_id,
        et.work_statement_id,
        et.team_id as employment_team_id,
        et.employment_term_status,
        et.job_title as employment_job_title,
        et.job_title_clean,
        et.seniority_level_clean,
        et.scope,
        et.et_state,
        et.et_country,
        et.compensation_scale as et_compensation_scale,
        et.compensation_currency as et_compensation_currency,
        et.compensation_rate as et_compensation_rate,
        et.annualized_compensation_estimated as et_annualized_compensation_estimated,
        et.compensation_rate_usd as et_compensation_rate_usd,
        et.annualized_compensation_estimated_usd as et_annualized_compensation_estimated_usd,
        et.annualized_earnings as et_annualized_earnings,
        et.annualized_earnings_usd as et_annualized_earnings_usd,
        et.is_active_employment_term,
        et.is_missing_contract,
        et.expected_end_date,
        et.actual_end_date,
        et.end_date,
        et.employment_term_effective_date::date as employment_term_effective_date,
        et.is_last_amendment,
        (case when he.contract_type_main = 'hris' then he.contract_start_date else et.effective_from end)::date as et_effective_from,
        et.effective_to::date as et_effective_to,
        (he.contract_start_date > current_date) as is_future_contract,
        case
            when et_effective_from > current_date then false
            when
                coalesce(et_effective_from, he.contract_start_date) <= current_date -- handle workers without amendments
                and (et_effective_to > current_date or et_effective_to is null) then true
            else false
        end as is_worker_active_today_amendment,
        case
            when he.contract_type_main != 'cmod'
                then
                    coalesce(is_worker_active_today_contract and is_worker_active_today_amendment, false) -- if a contract is not cmod, it should flag the row that has an active contract and amendment
            else is_worker_active_today_contract end  -- if it is cmod, the flag should have the same value as the is_worker_active_contract, as they don't have amendments, therefore having 1 row per worker
            as is_worker_active_today_row,
        max(is_worker_active_today_contract) over (partition by he.worker_id) as is_worker_active,
        esg.gender,
        esg.ethnicity,
        esg.pronouns,
        esg.disability_status,
        esg.neurodiversity,
        esg.religious_beliefs,
        esg.veteran_status,
        esg.sexual_orientation,
        case
            when is_worker_active_today_row then true else

                row_number()
                    over (
                        partition by he.worker_id
                        order by
                            is_worker_active_today_row desc,
                            he.contract_start_date desc,
                            coalesce(he.completion_date, current_date) desc,
                            coalesce(et_effective_from, he.contract_start_date) desc
                    )
                = 1
        end as is_last_record,
        (is_last_record and is_future_contract) as is_new_hire,
        case when he.contract_type_main != 'ic' then cr.worker_flc_multiplier else 1 end as flc_multiplier,
        case
            when he.contract_type_main != 'ic'
                then
                    round(coalesce(cr.annual_benefits_plan_cost_usd, 0) / 12, 2)
            else 0
        end as monthly_benefits_plan_cost_usd

    from hris_employees as he
        left join last_hris_compensation as lhc
            on he.hris_employment_id = lhc.hris_employment_id
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
        left join org_structure as org
            on he.hris_profile_id = org.hris_profile_id
        left join custom_fields as cf
            on he.hris_profile_id = cf.hris_profile_id
        left join direct_report_count as drc
            on he.hris_profile_id = drc.manager_hris_profile_id
        left join daily_pto_logs
            on he.work_email = daily_pto_logs.employee_deel_email
        left join countries as coc
            on he.contract_country = coc.country_code
        left join {{ ref('dim_department_lookup') }} as ddl
            on lower(org.org_department) = lower(ddl.department_hr)
        left join salesforce as sf
            on he.work_email = sf.email
        left join managers_multilayers as mm
            on he.worker_id = mm.worker_id
        left join employment_terms as et
            on he.contract_oid = et.contract_oid
        left join esg as esg
            on he.hris_profile_id = esg.hris_profile_id
        left join hris_address as ha
            on he.hris_profile_id = ha.hris_profile_id
        left join countries as co
            on ha.country = co.country_code
        left join nationalities as n
            on he.hris_profile_id = n.hris_profile_id
        left join immigration_wallet as iw
            on he.contract_oid = iw.contract_oid
        left join slack_data as sd
            on he.work_email = sd.work_email
        left join slack_data as manager_sd
            on he.manager_work_email = manager_sd.work_email
        left join bonuses as bonus
            on
                (concat(et.work_statement_id, bonus.work_statement_id) is not null and et.work_statement_id = bonus.work_statement_id)
                or (concat(et.work_statement_id, bonus.work_statement_id) is null and he.contract_oid = bonus.contract_oid)
        left join commission
            on
                (concat(et.work_statement_id, commission.work_statement_id) is not null and et.work_statement_id = commission.work_statement_id)
                or (concat(et.work_statement_id, commission.work_statement_id) is null and he.contract_oid = commission.contract_oid)
        left join costs_rates as cr
            on he.contract_country = cr.country_code
    where
        he.contract_status not in ('cancelled', 'rejected')
        and coalesce(ht.custom_termination_reason, '') != 'accepted not started (ans)'
        and coalesce(ht.termination_end_date > he.contract_start_date, true)
        and coalesce(he.completion_date > he.contract_start_date, true)

)

select *
from final
