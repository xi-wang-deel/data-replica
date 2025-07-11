-- dim_deel_employees_hris_cleaned.sql 

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

{%- set countries_tax_ids =
    [
        (('AL'), ('idNumber', 'PersonalIdNumber')),
        (('AR'), ('idNumber',)),
        (('AT'), ('socialInsuranceNumber',)),
        (('AZ'), ('socialSecurity',)),
        (('BA'), ('taxId',)),
        (('BG'), ('unifiedCivilNumber(Ucn)',)),
        (('KH'), ('idNumber',)),
        (('CN'), ('idNumber',)),
        (('CO'), ('idNumber',)),
        (('CR'), ('idNumber',)),
        (('CI'), ('CNPSNumber', 'idNumber')),
        (('CY'), ('taxId', 'socialInsuranceNumber')),
        (('CZ'), ('idNumber',)),
        (('EE'), ('idNumber',)),
        (('HK'), ('idNumber',)),
        (('JP'), ('idNumber',)),
        (('LT'), ('idNumber',)),
        (('MD'), ('idNumber',)),
        (('MK'), ('idNumber', 'EMBT')),
        (('PK'), ('idNumber',)),
        (('PE'), ('idNumber',)),
        (('RO'), ('idNumber',)),
        (('SK'), ('idNumber',)),
        (('KR'), ('idNumber',)),
        (('TH'), ('idNumber',)),
        (('TN'), ('CIN', 'socialSecurityNumber', 'idNumber')),
        (('TW'), ('taiwanIdNumber', 'idNumber')),
        (('TZ'), ('nationalIdentificationNumber', 'taxRefNumber')),
        (('ZA'), ('taxId','idNumber')),
        (('TR'), ('taxId','idNumber')),
        (('UA'), ('taxId',)),
        (('UY'), ('idNumber',)),
        (('UY'), ('idNumber',)),
        (('VN'), ('taxIdNumber', 'idNumber')),
        (('ZM'), ('f_TaxIDTPIN', 'f_SocialSecurityNumber')),
        (('SI'), ('taxCardNumber', 'idNumber')),
        (('RU'), ('taxId',)),
        (('RS'), ('taxId', 'idNumber')),
        (('PY'), ('PYLocalID','idNumber')),
        (('NA'), ('taxId', 'idNumber')),
        (('NG'), ('taxId', 'nin')),
        (('MA'), ('CNSS', 'idNumber')),
        (('MZ'), ('MZTaxpayerNumber', 'MZSocialSecurityNumber')),
        (('MU'), ('taxId', 'idNumber', 'nationalIdNumber')),
        (('MT'), ('socialSecurityNumber', 'whatIsYoursTaxCardNumber','idCardNumber', 'idNumber')),
        (('LV'), ('taxId', 'idNumber')),
        (('XK'), ('personalIdentificationNumber',)),
        (('KZ'), ('idNumber', 'individualIdentificationNumber')),
        (('HU'), ('taxId', 'TAJ')),
        (('IC'), ('taxIdNumber',)),
        (('ID'), ('kartuTandaPenduduk', 'taxId')),
        (('ET'), ('ETTaxIdentificationNumber',)),
        (('FI'), ('idNumber','finnishPersonalIdNumber')),
        (('HN'), ('taxNumber', 'idNumber')),
        (('GR'), ('taxNumber', 'socicalSecurityIdNumber', 'idNumber')),
        (('EG'), ('socialInsuranceNumber','idNumber',)),
        (('CL'), ('nationalIdentificationNumber',)),
        (('AU'), ('taxFileNumber', 'usiMemberNumber', 'smsfABN', 'smsfAccountNumber')),
        (('NO'), ('idNumber', 'passportNumber', 'dNumber')),
        (('FR'), ('ssin',)),
        (('BR'), ('CPF', 'idNumber','CTPS', 'PIS')),
        (('CA'), ('socialInsurance',)),
        (('DE'), ('insuranceNumber', 'taxId', 'vwlContractNumber', 'f_VisaNumber')),
        (('IN'), ('panCardNumber', 'idNumber', 'passportNumber', 'adharCardNumber', 'UANNumber')),
        (('IL'), ('National ID', 'idNumber')),
        (('ES'), ('socialSecurity', 'taxId', 'passportNumber', 'idNumber', 'spouseTaxId')),
        (('GB'), ('nationalInsuranceNumber','passportNumber')),
        (('US'), ('socialSecurity',)),
        (('IT'), ('taxId', 'f_VisaNumber')),
        (('DK'), ('cprSocialSecurityNumber', 'idNumber', 'passportNumber')),
        (('NL'), ('BSN','passportNumber')),
        (('CH'), ('ahvNumber',)),
        (('SE'), ('socialSecurityNumber', 'idNumber', 'passportNumber')),
        (('BE'), ('inszNumber', 'idNumber', 'nrn')),
        (('SG'), ('PESEL', 'identifyingNumber', 'idNumber', 'passportNumber')),
        (('HR'), ('OIB',)),
        (('IE'), ('PPSN',)),
        (('MY'), ('NRIC',)),
        (('MX'), ('RFC',)),
        (('NZ'), ('IRD',)),
        (('PH'), ('TIN',)),
        (('PL'), ('PESEL',)),
        (('LK'), ('taxIdNumber',)),
        (('PT'), ('socialSecurity', 'taxpayerNumber', 'idNumber', 'ptSpouseTaxID', 'ptChildrenTaxID'))
    ]
%}

with workers_info as (
    select
        wi.hris_employment_id,
        wi.client_legal_entity_id,
        wi.group_id,
        wi.contract_id, -- old contract_oid
        wi.contract_status,
        wi.contract_type,
        wi.worker_id,
        wi.external_id,
        wi.deel_people_id,
        le.name as legal_entity_name,
        wi.preferred_first_name,
        wi.preferred_last_name,
        wi.preferred_full_name as preferred_name,
        wi.legal_first_name,
        wi.legal_middle_name,
        wi.legal_last_name,
        wi.worker_status as detailed_status,
        wi.work_email,
        wi.personal_email,
        wi.phone_number,
        wi.date_of_birth,
        to_char(wi.date_of_birth, 'MM-DD') as birthday,
        wi.full_address,
        wi.full_postal_address,
        wi.full_contract_address,
        wi.street,
        wi.state_province,
        wi.city,
        wi.zip_code,
        wi.residence_country_code,
        wi.contract_country_code,
        wi.start_date as worker_start_date,
        wi.contract_start_date::date as contract_start_date,
        wi.contract_created_at::date as contract_created_at,
        wi.tenure_days,
        wi.tenure_months,
        wi.tenure_years,
        case
            when wi.tenure_months <= 5 then '0-5 Months'
            when wi.tenure_months >= 6 and wi.tenure_months <= 11 then '6-11 Months'
            when wi.tenure_months >= 12 and wi.tenure_months <= 24 then '1-2 Years'
            when wi.tenure_months >= 25 then '2+ Years'
        end as tenure_tier,
        wi.is_manager,
        coalesce(wi.direct_reports_count, 0) as count_direct_reports,
        wi.manager_preferred_name,
        wi.manager_first_name,
        wi.manager_last_name,
        wi.manager_work_email,
        wi.manager_worker_id,
        wi.group_name,
        wi.seniority as seniority_level,
        trim(wi.job_title) as job_title,
        wi.nationality_country_code as nationality,
        wi.timezone,
        wi.gender,
        wi.ethnicity
    from
        {{ ref('dim_workers_source') }} as wi
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on wi.client_legal_entity_id = le.legal_entity_id
    where wi.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

last_currency_exchange_rates as ( -- Getting the most recent exchange rate of every currency
    select * from {{ ref('int_forex') }}
    qualify row_number() over (partition by to_currency order by conversion_date desc) = 1
),

contracts_info as (
    select
        cs.contract_id, -- old contract_oid field
        cs.is_primary_employment,
        cs.contract_category,
        cs.actual_end_date::date as actual_end_date,
        case
            when cs.contract_category = 'independent_contractor' then 'ic'
            when cs.contract_category = 'hris_direct_employee' then 'hris'
            when cs.contract_category = 'global_payroll' then 'gp'
            when cs.contract_category = 'hris_independent_contractor' then 'cmod'
            else cs.contract_category
        end as contract_type_main,
        cs.compensation_currency,
        cs.compensation_scale,
        cs.compensation_rate,
        case
            when cs.compensation_scale = 'annual' then cs.compensation_rate
            when cs.compensation_scale = 'monthly' then cs.compensation_rate * 12
            when (cs.compensation_scale = 'biweekly') then round(52.143 / 2 * cs.compensation_rate, 2) --1y= 52.143 weeks x 2 (copied from int_employment_terms)
            when cs.compensation_scale = 'semimonthly' then cs.compensation_rate * 24
            when cs.compensation_scale = 'daily' then round(260 * cs.compensation_rate, 2) --1y= 260 working days excluding public holidays (copied from int_employment_terms)
            when cs.compensation_scale = 'weekly' then round(52.143 * cs.compensation_rate, 2) --1y= 52.143 weeks (copied from int_employment_terms)
        end as base_annual_compensation,
        round(cs.compensation_rate / fx_t.fx_rate, 2) as estimated_usd_rate,

        case
            when cs.compensation_scale = 'annual' then estimated_usd_rate
            when cs.compensation_scale = 'monthly' then estimated_usd_rate * 12
            when (cs.compensation_scale = 'biweekly') then round(52.143 / 2 * estimated_usd_rate, 2) --1y= 52.143 weeks x 2 (copied from int_employment_terms)
            when cs.compensation_scale = 'semimonthly' then estimated_usd_rate * 24
            when cs.compensation_scale = 'daily' then round(260 * estimated_usd_rate, 2) --1y= 260 working days excluding public holidays (copied from int_employment_terms)
            when cs.compensation_scale = 'weekly' then round(52.143 * estimated_usd_rate, 2) --1y= 52.143 weeks (copied from int_employment_terms)
        end as estimated_usd_base_annual_compensation
    from
        {{ ref('dim_worker_contracts_source') }} as cs
        left join last_currency_exchange_rates as fx_t
            on cs.compensation_currency = fx_t.to_currency
    where cs.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

tax_info as (
    select
        c.contract_oid as contract_id,
        case
            {%- for entry in countries_tax_ids %}
                {%- for doc in entry[1] %}
                    when
                        wi.contract_country_code = '{{ entry[0] }}'
                        and coalesce(
                            nullif(c.data['additionalInfo']['{{ doc }}']::text, ''), nullif(c2.data['additionalInfo']['{{ doc }}']::text, '')
                        ) is not null
                        then '{{ doc }}'
                {%- endfor %}
            {%- endfor %}
        end as tax_doc_name,

        case
            {%- for entry in countries_tax_ids %}
                when wi.contract_country_code = '{{ entry[0] }}'
                    then
                        {% if entry[1] | length == 1 %}
                            {% set doc = entry[1] | replace(',','') | replace ('(', '') | replace (')','') %}
                            coalesce(
                                case
                                    when
                                        c.data['additionalInfo'][{{ doc }}]::text = ''
                                        or contains(lower(c.data['additionalInfo'][{{ doc }}]::text), 'skipreason')
                                        then null
                                    else c.data['additionalInfo'][{{ doc }}]::text
                                end,
                                case
                                    when
                                        c2.data['additionalInfo'][{{ doc }}]::text = ''
                                        or contains(lower(c2.data['additionalInfo'][{{ doc }}]::text), 'skipreason')
                                        then null
                                    else c2.data['additionalInfo'][{{ doc }}]::text
                                end
                            )

                        {% else %}
                            coalesce(
                                {%- for doc in entry[1] %}
                                    case
                                        when
                                            c.data['additionalInfo']['{{ doc }}']::text = ''
                                            or contains(lower(c.data['additionalInfo']['{{ doc }}']::text), 'skipreason')
                                            then null
                                        else c.data['additionalInfo']['{{ doc }}']::text
                                    end,
                                    case
                                        when
                                            c2.data['additionalInfo']['{{ doc }}']::text = ''
                                            or contains(lower(c2.data['additionalInfo']['{{ doc }}']::text), 'skipreason')
                                            then null
                                        else c2.data['additionalInfo']['{{ doc }}']::text
                                    end

                                    {% if not loop.last %} , 
                                    {%- endif %} 
                                {%- endfor %}
                            )
                        {% endif %}
            {%- endfor %}

        end as tax_doc_number
    from {{ ref('stg_deel_public__contract') }} as c
        inner join workers_info as wi
            on c.contract_oid = wi.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__contract') }} as c2
            on ec.employee_contract_id = c2.contract_id
),

ssn_info as (
    select
        c.contract_oid,
        c.data['additionalInfo']['socialSecurity']::text as ssn
    from {{ ref('stg_deel_public__contract') }} as c
),

termination_reasons_mapping as (
    select *
    from {{ ref ('stg_deel__termination_reasons_mapping') }}
),

terminations as (
    select
        t.contract_id,
        t.termination_end_date,
        case
            when not t.is_termination_executed then null
            else t.termination_impact
        end as termination_impact,
        case
            when not t.is_termination_executed then null
            else t.custom_termination_reason
        end as custom_termination_reason,
        case
            when not t.is_termination_executed then null
            else coalesce(tm.new_reason, t.custom_termination_reason, t.termination_reason)
        end as termination_reason, -- replacing the old termination reasons to the new ones
        case
            when not t.is_termination_executed then null
            when trt.termination_reason is not null then trt.termination_type
            when t.termination_type = 'TERMINATION' then 'Involuntary'
            when t.termination_type = 'RESIGNATION' then 'Voluntary'
        end as termination_type,
        t.is_eligible_for_rehire
    from {{ ref('dim_worker_terminations_source') }} as t
        left join termination_reasons_mapping as tm
            on lower(tm.old_reason) = lower(coalesce(t.custom_termination_reason, t.termination_reason))
        left join {{ ref('termination_reasons_types') }} as trt
            on coalesce(tm.new_reason, t.custom_termination_reason, t.termination_reason) = trt.termination_reason
    where t.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

org_structure_base_route as ( -- The base of org structure, regarding departments and teams
    select
        hp.hris_profile_oid,
        hp.first_name,
        hp.last_name,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Org Department' then ht.hris_team_name end)
            as org_department,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Finance Department' then ht.hris_team_name end)
            as finance_department,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Division' then ht.hris_team_name end)
            as division,
        case when ht.hris_team_id = p.hris_team_id then ht.hris_team_name_route end as department_route_base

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
        and (org.org_structure_name in ('Org Department', 'Finance Department', 'Division'))
        and p.is_supportive = false
    group by all
),

org_structure_base as (
    select
        hris_profile_oid,
        first_name,
        last_name,
        max(org_department) as org_department,
        max(finance_department) as finance_department,
        max(division) as division,
        max(case when trim(split_part(department_route_base, ' / ', -1)) = trim(org_department) then department_route_base end) as department_route,
        trim(split_part(department_route, ' / ', 1)) as department_top_level,
        {%- for i in range (2,10) %}
            trim(split_part(department_route, ' / ', {{ i }})) as department_tier_{{ i }} {%- if not loop.last %}, {%- endif %}
        {%- endfor %}
    from org_structure_base_route
    group by all
),

org_structure as ( -- Get Org Chart fields from HRIS for Deelers
    select
        hris_profile_oid,
        first_name,
        last_name,
        {%- for i in range (2,10) %}
            department_tier_{{ i }},
        {%- endfor %}
        max(org_department) as org_department,
        max(finance_department) as finance_department,
        max(division) as division,
        max(case when org_department is not null then department_route end) as department_route,
        trim(max(case when org_department is not null then department_top_level end)) as department_top_level
    from org_structure_base
    group by all
),

custom_fields as ( -- CTE to get custom field data
    select
        deel_people_id,
        custom_fields['Acquired Org']::text as acquired_org,
        custom_fields['ATS request number']::text as ats_request_number,
        custom_fields['Dietary restrictions']::text as dietary_restrictions,
        custom_fields['Hybrid?']::boolean as is_hybrid,
        custom_fields['Language(s)']::text as language,
        custom_fields['On Visa']::boolean as is_on_visa,
        custom_fields['Original Start Date']::text as original_start_date,
        custom_fields['Referred by']::text as referred_by,
        custom_fields['Region']::text as region,
        coalesce(custom_fields['Rehire?']::text = 'Yes', false) as is_rehire,
        custom_fields['Sales Product Line']::text as sales_product_line,
        custom_fields['Sales Region']::text as sales_region,
        custom_fields['Sales Segment']::text as sales_segment,
        custom_fields['Sales SubRegion']::text as sales_subregion,
        custom_fields['Sales Team']::text as sales_team,
        custom_fields['Source ATS']::text as source_ats,
        custom_fields['Sponsored By Deel']::boolean as is_sponsored_by_deel,
        custom_fields['T-shirt size (unisex)']::text as tshirt_size,
        custom_fields['Traveler Information: Passport Issuing Country']::text as passport_issuing_country,
        custom_fields['Traveler Information: Passport Number']::text as passport_number,
        custom_fields['Visa Expiration']::text as visa_expiration_date,
        custom_fields['Visa Type']::text as visa_type,
        coalesce(custom_fields['Accredited Investor?']::text = 'Yes', false) as is_accredited_investor,
        custom_fields['Job Profile']::text as job_profile

    from {{ ref('dim_workers_source') }}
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
    where hp1.organization_id = 3536 or hp2.organization_id = 3536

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
        left join {{ ref('int_eor_sow') }} as e_sow on vc.eor_sow_id = e_sow.eor_sow_id
        left join {{ ref('dim_eor_contracts') }} as e_con on e_sow.eor_contract_id = e_con.eor_contract_id
        left join {{ ref('stg_deel_public__contract') }} as c on e_con.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp on c.hris_profile_id = hp.hris_profile_id
    where hp.organization_id = 3536
),

last_variable_compensation as ( -- As we don't have an 'inactive' status for bonus and commissions and a worker can just have one of them at time, we need to get the last entry
    select b.*
    from variable_compensation_base as b
        left join {{ ref('ddd_int_employment_terms') }} as et
            on b.work_statement_id = et.work_statement_id
    where
        lower(b.title) in ('bonus', 'commission', 'commissions')
        and (
            (lower(b.status) = 'active' and coalesce(et.employment_term_status, '') != 'outdated')
            or (lower(b.status) = 'pending' and et.employment_term_status = 'active')
        )
    -- This will retrieve all the variable compensation where their status is active and the associated employment term is not outdated
    -- or when the variable compensation is pending but the employment term is already active
    qualify row_number() over (partition by b.contract_oid order by b.effective_date desc, b.updated_at desc) = 1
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
    from last_variable_compensation as vcb
        left join last_currency_exchange_rates as fx_t
            on vcb.currency = fx_t.to_currency
    where lower(vcb.title) = 'bonus' and lower(fx_t.from_currency) = 'usd'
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
    from last_variable_compensation as vcb
        left join last_currency_exchange_rates as fx_t
            on vcb.currency = fx_t.to_currency
    where (lower(vcb.title) = 'commission' or lower(vcb.title) = 'commissions') and lower(fx_t.from_currency) = 'usd'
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
        os.hris_profile_oid,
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
        max(coalesce(cf.job_profile, cr.job_profile, ljp.job_profile)) as job_profile,
        max(cr.job_level) as job_level
    from workers_info as wi
        left join countries as coc
            on wi.contract_country_code = coc.country_code
        left join country_tiers as ct
            on coc.country_name = ct.country
        left join custom_fields as cf
            on wi.deel_people_id = cf.deel_people_id
        left join org_structure as org
            on wi.deel_people_id = org.hris_profile_oid
        left join {{ ref('dim_compensation_ranges') }} as cr
            on
                ct.tier = cr.country_tier
                and wi.job_title = cr.job_title
                and org.department_top_level = cr.department
        left join {{ ref('dim_legacy_job_profiles') }} as ljp
            on wi.job_title = ljp.legacy_job_title
    group by all
),

genders as (
    select
        wi.contract_id,
        coalesce(c.data['additionalInfo']['gender'], c2.data['additionalInfo']['gender'])::text as gender
    from
        {{ ref('stg_deel_public__contract') }} as c
        inner join workers_info as wi on c.contract_oid = wi.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__contract') }} as c2 on ec.employee_contract_id = c2.contract_id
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
        and s.old_value is not null
        and s.old_value != ''
    qualify row_number() over (partition by wi.worker_id order by s.changed_at desc) = 1
),

company_tax_ids as (
    select
        w.contract_id,
        p.company_tax_id,
        p.company_data['personal']['ssn']::varchar as ssn,
        p.company_data['invoice']['vatId']::varchar as company_vat_id
    from workers_info as w
        inner join {{ ref('stg_deel_public__contract') }} as c
            on w.contract_id = c.contract_oid
        inner join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
),

consolidated_comp_source as (
    select
        worker_id,
        compensation_mid_value,
        commission_split_percentage,
        equity_level,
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

final as (
    select
        wi.* exclude gender,
        hp.hris_profile_id,
        sf.sfdc_user_id,
        jc.role_change_date,
        case
            when wi.contract_start_date > current_date or wi.contract_start_date is null then 0
            when
                coalesce(ci.actual_end_date, t.termination_end_date) is null
                or coalesce(ci.actual_end_date, t.termination_end_date) > current_date
                then datediff(day, coalesce(jc.role_change_date, wi.contract_start_date), current_date)
            when
                coalesce(ci.actual_end_date, t.termination_end_date) between jc.role_change_date and current_date
                then datediff(day, coalesce(jc.role_change_date, wi.contract_start_date), coalesce(ci.actual_end_date, t.termination_end_date))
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
        (sf.sfdc_user_id is not null) as is_salesforce_user,
        sf.sfdc_team,
        sf.sfdc_products,
        sf.sfdc_sales_lead,
        sf.region as salesforce_region,
        sf.sub_region as salesforce_sub_region,
        sf.user_sales_segment,
        case
            when wi.worker_start_date > current_date then 'future start'
            when wi.worker_start_date <= current_date and coalesce(ci.actual_end_date > current_date, true) then 'active'
            else 'terminated'
        end as worker_status,
        sd.slack_user_id,
        case
            when year(wi.date_of_birth) between 2009 and 2025 then 'Alpha'
            when year(wi.date_of_birth) between 1997 and 2008 then 'Gen Z'
            when year(wi.date_of_birth) between 1981 and 1996 then 'Millenials (Gen Y)'
            when year(wi.date_of_birth) between 1965 and 1980 then 'Gen X'
            when year(wi.date_of_birth) between 1946 and 1964 then 'Boomers'
            when year(wi.date_of_birth) between 1928 and 1945 then 'Silent'
        end as generation_bucket,
        coalesce(wi.gender, g.gender) as gender,
        co.country_name as residence_country,
        co.deel_region as residence_deel_region,
        co.sub_region as residence_deel_sub_region,
        coc.country_name as contract_country,
        coc.deel_region as contract_deel_region,
        coc.sub_region as contract_deel_sub_region,
        ct.tier::int as country_tier,
        coc.region_tier as region_tier,
        ci.contract_type_main,
        ci.compensation_currency as base_pay_currency,
        ci.compensation_scale as base_pay_scale,
        ci.compensation_rate as base_pay_rate,
        ci.estimated_usd_base_annual_compensation,
        ci.base_annual_compensation,
        bonus.effective_date::date as bonus_effective_date,
        bonus.currency as bonus_currency,
        bonus.type as bonus_type,
        bonus.frequency as bonus_frequency,
        bonus.target_bonus_amount,
        bonus.target_bonus_annual_amount as target_annual_bonus,
        commission.target_commission_amount_estimated_usd,
        bonus.target_bonus_annual_amount_estimated_usd,
        round(div0(bonus.target_bonus_annual_amount_estimated_usd, ci.estimated_usd_base_annual_compensation), 2) as target_annual_bonus_pct_base_pay,
        round(
            div0(
                bonus.target_bonus_annual_amount_estimated_usd,
                (ci.estimated_usd_base_annual_compensation + bonus.target_bonus_annual_amount_estimated_usd)
            ),
            2
        )
            as target_annual_bonus_pct_total_compensation,
        coalesce(bonus.target_bonus_annual_amount_estimated_usd, 0)
        + coalesce(commission.target_commission_amount_estimated_usd, 0)
        + coalesce(ci.estimated_usd_base_annual_compensation, 0) as ote_usd,
        commission.effective_date::date as commission_effective_date,
        commission.currency as commission_currency,
        commission.type as commission_type,
        commission.frequency as commission_frequency,
        commission.target_commission_amount as on_target_commission,
        cf.original_start_date,
        case when ci.contract_type_main = 'ic' then 'contractor' else 'fte' end as type,
        ddl.parent_department,
        org.division,
        org.org_department as department,
        org.finance_department,
        org.department_top_level,
        org.department_route,
        {%- for i in range (2,10) %}
            org.department_tier_{{ i }},
        {%- endfor %}
        ddl.control_mapping as business_control,
        rdm.hc_planning_group,
        ddl.hr_business_partner,
        ddl.hrbp_email,
        ddl.dept_head as department_head,
        ddl.finance_department_mapping as sot_finance_department,
        equal_null(lower(ddl.finance_department_mapping), lower(org.finance_department)) as is_correct_finance_department,
        case
            when coalesce(cs.job_level, jp.job_level) like any ('PM%', 'TM%', 'E%') then true
            when
                contains(wi.job_title, ',')
                and not contains(wi.job_title, cf.acquired_org)
                and not coalesce(cs.job_level, jp.job_level) like any ('P%', 'S%', 'T%')
                then true
            when wi.count_direct_reports > 0 then true
            else false
        end as has_manager_role,
        {%- for i in range(2,11) %}
            mm.manager_level_{{ i }},
        {% endfor %}
        mm.manager_route,
        mm.manager_email_route,
        cf.acquired_org,
        cf.ats_request_number,
        cf.dietary_restrictions,
        cf.is_hybrid,
        cf.language,
        cf.is_on_visa,
        cf.referred_by,
        cf.region,
        cf.is_rehire,
        cf.sales_product_line,
        cf.sales_region,
        cf.sales_segment,
        cf.sales_subregion,
        cf.sales_team,
        cf.source_ats,
        cf.is_sponsored_by_deel,
        cf.tshirt_size,
        cf.passport_issuing_country,
        cf.passport_number,
        cf.visa_expiration_date,
        cf.visa_type,
        cf.is_accredited_investor,
        coalesce(jp.job_profile, cs.job_profile_mapping) as job_profile,
        coalesce(cs.job_level, jp.job_level) as job_level,
        t.* exclude contract_id,
        case
            when ti.tax_doc_name is not null then ti.tax_doc_name
            when cf.passport_number is not null and ci.contract_type_main != 'ic' then 'Passport Number'
        end as tax_doc_name,
        case
            when ti.tax_doc_number is not null then ti.tax_doc_number
            when cf.passport_number is not null and ci.contract_type_main != 'ic' then cf.passport_number
        end as tax_doc_number,
        coalesce(si.ssn, ip.ssn) as ssn,
        ip.company_tax_id,
        ip.company_vat_id,
        (coalesce(wi.contract_start_date, wi.worker_start_date) > current_date) as is_future_contract,
        case when ci.contract_type_main != 'ic' then cr.worker_flc_multiplier else 1 end as flc_multiplier,
        case when ci.contract_type_main != 'ic' then cr.annual_benefits_plan_cost_usd else 0 end as annual_benefits_plan_cost,
        round((ote_usd * flc_multiplier + annual_benefits_plan_cost), 2) as annual_worker_cost_usd_estimated,
        round(annual_worker_cost_usd_estimated / 12, 2) as monthly_worker_cost_usd_estimated,
        ci.actual_end_date,
        cs.compensation_mid_value,
        cs.commission_split_percentage,
        cs.equity_level,
        cs.job_level_description,
        cs.job_level_number,
        cs.eeo_category,
        current_timestamp as loaded_at

    from workers_info as wi
        left join contracts_info as ci
            on wi.contract_id = ci.contract_id
        left join terminations as t
            on wi.contract_id = t.contract_id
        left join org_structure as org
            on wi.deel_people_id = org.hris_profile_oid
        left join custom_fields as cf
            on wi.deel_people_id = cf.deel_people_id
        left join countries as coc
            on wi.contract_country_code = coc.country_code
        left join {{ ref('dim_department_lookup') }} as ddl
            on lower(org.org_department) = lower(ddl.department_hr)
        left join managers_multilayers as mm
            on wi.worker_id = mm.worker_id
        left join countries as co
            on wi.residence_country_code = co.country_code
        left join slack_data as sd
            on wi.work_email = sd.work_email
        left join bonuses as bonus
            on wi.contract_id = bonus.contract_oid
        left join commission
            on wi.contract_id = commission.contract_oid
        left join costs_rates as cr
            on wi.contract_country_code = cr.country_code
        left join recruiting_department_mapping as rdm
            on wi.deel_people_id = rdm.hris_profile_oid
        left join salesforce as sf
            on wi.work_email = sf.email
        left join ssn_info as si
            on wi.contract_id = si.contract_oid
        left join tax_info as ti
            on wi.contract_id = ti.contract_id
        left join country_tiers as ct
            on coc.country_name = ct.country
        left join job_profiles as jp
            on wi.worker_id = jp.worker_id
        left join genders as g
            on wi.contract_id = g.contract_id
        left join job_changes as jc
            on wi.worker_id = jc.worker_id
        left join company_tax_ids as ip
            on wi.contract_id = ip.contract_id
        left join consolidated_comp_source as cs
            on wi.worker_id = cs.worker_id::number
        left join hris_profiles as hp
            on wi.worker_id = hp.worker_id
    where
        wi.contract_status not in ('cancelled', 'rejected')
        and coalesce(ci.actual_end_date > wi.contract_start_date, true)
        and coalesce(t.custom_termination_reason, '') != 'accepted not started (ans)'
)


select *
from final
