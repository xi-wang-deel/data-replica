-- dim_deel_employees_hris.sql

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
        hp.preferred_name,

        hps.direct_manager_id as manager_hris_profile_id,
        manager_information.first_name as manager_first_name,
        manager_information.last_name as manager_last_name,
        manager_information.work_email as manager_work_email,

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
            a.street, ', ', a.city, ', ', state_province, ', ', a.zip, ', ', a.country
        ) as full_address,

        le.name as legal_entity_name,

        coalesce(eth.name, hpd.other_ethnicity) as ethnicity,
        coalesce(hg.name, hpd.other_gender) as gender,

        t.name as people_list_group,

        hp.* exclude hris_profile_id
    from {{ ref('stg_deel_public__hris_employments') }} as he
        inner join hris_profiles as hp
            on he.hris_profile_id = hp.hris_profile_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on he.contract_oid = c.contract_oid
        left join {{ ref('int_contracts') }} as int_con
            on he.contract_oid = int_con.contract_oid
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on hp.address_id = a.address_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on he.client_legal_entity_id = le.legal_entity_id
        left join raw.deel_public.hris_profile_demographics as hpd
            on hp.hris_profile_id = hpd.hris_profile_id
        left join raw.deel_public.hris_ethnicities as eth
            on hpd.hris_ethnicity_id = eth.id
        left join raw.deel_public.hris_genders as hg
            on hpd.hris_gender_id = hg.id
        left join {{ ref('dim_team') }} as t
            on he.team_id = t.team_id

),

org_structure as ( -- Get Org Chart fields from HRIS for Deelers
    select
        hp.hris_profile_id,
        hp.first_name,
        hp.last_name,
        p.role_id,
        p.created_at as position_created_at,
        max(case when ht.id = p.hris_team_id then ht.name end) as team_name,
        max(case when ht.id = p.hris_team_id then parent_ht.name end) as department
    from raw.deel_public.hris_teams as ht
        inner join raw.deel_public.hris_org_structures as org
            on ht.hris_org_structure_id = org.id
        left join raw.deel_public.hris_positions as p
            on ht.id = p.hris_team_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on p.hris_profile_id = hp.hris_profile_oid
        left join raw.deel_public.hris_teams as parent_ht
            on ht.parent_id = parent_ht.id
    where
        org.organization_id = 3536
        and p.id is not null
    group by all
    qualify row_number() over (partition by hp.hris_profile_id order by p.created_at desc) = 1
),

last_hris_compensation as ( -- Get the most recent HRIS compensation record for each Deel HRIS Profile
    select
        hc.hris_compensation_id,
        hc.hris_employment_id,
        hc.rate,
        hc.scale,
        hc.currency,
        hc.compensation_type,
        hc.created_at
    from {{ ref('stg_deel_public__hris_compensations') }} as hc
        inner join hris_employees as he
            on hc.hris_employment_id = he.hris_employment_id
    qualify row_number() over (partition by he.hris_employment_id order by hc.created_at desc) = 1
),

hris_terminations as ( -- CTE for Terminations
    select
        contract_id,
        termination_reason,
        is_termination_addressable,
        termination_end_date
    from {{ ref('int_contract_terminations') }}
),

custom_fields as ( -- CTE to get custom field data for 3 key fields
    select
        cf.hris_profile_id,
        max(case when f.custom_field_id = 310034 then cf.value end) as region,
        max(case when f.custom_field_id = 284999 then cf.value end) as tshirt_size,
        max(case when f.custom_field_id = 256677 then cf.value end) as acquired_org,
        max(case when f.custom_field_id = 284967 then cf.value end) as ats_request_number,
        max(case when f.custom_field_id = 284969 then cf.value end) as source_ats,
        coalesce(max(case when f.custom_field_id = 310351 then cf.value end), false) as is_rehire,
        max(case when f.custom_field_id = 284966 then cf.value end) as referred_by
    from {{ ref('stg_deel_public__hris_profile_custom_fields') }} as cf
        left join {{ ref('stg_deel_public__custom_fields') }} as f on cf.custom_field_id = f.custom_field_id
    where f.custom_field_id in (256677, 284999, 310034, 284966, 310351, 284969, 284967)
    group by 1
),

variable_compensation_base as ( -- CTE to build variable compensation base for Deelers, includes all var comp types
    select
        hp.hris_profile_id,
        c.contract_oid,
        cvc.title,
        cvc.type,
        cvc.frequency,
        cvc.compensation_amount,
        cvc.effective_date,
        cvc.currency,
        cvc.status,
        cvc.conditions
    from {{ ref('stg_deel_public__contract_variable_compensations') }} as cvc
        inner join {{ ref('stg_deel_public__variable_compensations_work_statements') }} as vcws
            on cvc.variable_compensation_id = vcws.variable_compensation_id
        inner join {{ ref('stg_deel_public__work_statements') }} as ws
            on vcws.work_statement_id = ws.work_statement_id
        inner join {{ ref('stg_deel_public__contract') }} as c
            on ws.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on c.hris_profile_id = hp.hris_profile_id
    where hp.organization_id = 3536
),

bonuses as ( -- CTE to extract out just Bonuses from variable compensation base and apply transformations
    select
        hris_profile_id,
        contract_oid,
        frequency,
        status,
        case
            when frequency = 'QUARTERLY' then compensation_amount * 4
            else compensation_amount
        end as target_bonus_amount,
        currency,
        effective_date
    from variable_compensation_base
    where title = 'Bonus'
    qualify row_number() over (partition by hris_profile_id order by effective_date desc) = 1
),

commission as ( -- CTE to extract out just Commissions from variable compensation base and apply transformations
    select
        hris_profile_id,
        contract_oid,
        frequency,
        status,
        compensation_amount as target_commission_amount,
        currency,
        effective_date
    from variable_compensation_base
    where title = 'Commission'
    qualify row_number() over (partition by hris_profile_id order by effective_date desc) = 1
),

direct_report_count as ( -- Counts the number of direct reports per Manager
    select
        manager_hris_profile_id,
        count(distinct hris_profile_id) as count_direct_reports
    from hris_employees
    where manager_hris_profile_id is not null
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

countries as (
    select
        alpha_2 as country_code,
        webflow_name as country_name
    from {{ ref('int_country') }}
),

final as (
    select
        he.hris_profile_id,
        he.hris_employment_id,
        he.client_legal_entity_id,
        he.team_id,
        he.contract_oid,
        he.contract_id,
        he.worker_id,
        he.preferred_name,
        he.first_name,
        he.middle_name,
        he.last_name,
        null as legal_first_name,
        null as legal_middle_name,
        null as legal_last_name,
        he.work_email,
        null as invite_email,
        he.email as personal_email,
        he.phone_number,
        he.date_of_birth,
        null as birthday,
        he.ssn,
        he.passport_number,
        he.full_address,
        he.street,
        he.state_province,
        he.city,
        he.country as country_code,
        case
            when co.country_name = 'The United States of America' then 'United States'
            else co.country_name
        end
            as country,
        he.contract_country as contract_country_code,
        case
            when coc.country_name = 'The United States of America' then 'United States'
            else coc.country_name
        end
            as contract_country,
        null as year_end_compensation_increase_pct,
        lhc.currency,
        case
            when lhc.scale = 'annual' then lhc.rate
            when lhc.scale = 'monthly' then lhc.rate * 12
            when lhc.scale = 'semimonthly' then lhc.rate * 24
        end as base_compensation,
        bonus.target_bonus_amount as target_annual_bonus,
        round(bonus.target_bonus_amount / base_compensation, 2) as target_annual_bonus_pct,
        commission.target_commission_amount as on_target_commission,
        round(commission.target_commission_amount / base_compensation, 2) as commission_pct_split,
        commission.target_commission_amount + base_compensation + bonus.target_bonus_amount as ote_compensation,
        null as offer_accepted_date,
        he.start_date,
        null as original_start_date,
        he.completion_date,
        he.hiring_status as status,
        he.is_contract_active_now,
        he.contract_type_main,
        case when he.contract_type_main = 'ic' then 'contractor' else 'fte' end as type,
        null as overtime_exemption,
        coalesce(org.department, org.team_name) as department,
        case when org.department is not null then org.team_name end as team_name,
        he.people_list_group,
        coalesce(drc.count_direct_reports >= 1, false) as is_manager,
        drc.count_direct_reports,
        he.manager_hris_profile_id,
        he.manager_first_name,
        he.manager_last_name,
        he.manager_work_email,
        null as teams,
        null as sales_region,
        null as sales_segment,
        null as sales_product_line,
        null as sales_team,
        he.seniority_level,
        he.job_title,
        null as location,
        null as duties,
        null as weekly_hours,
        ht.is_termination_addressable,
        ht.termination_reason,
        ht.termination_end_date,
        he.legal_entity_name,
        he.ethnicity,
        he.gender,
        null as eeo_reporting_classification,
        null as language,
        null as options_holder_type,
        he.timezone,
        cf.acquired_org,
        cf.region,
        cf.tshirt_size,
        cf.ats_request_number,
        cf.source_ats,
        cf.is_rehire,
        cf.referred_by,

        -- PTO Log Fields from Deel Time Off Plugin in Slack
        daily_pto_logs.min_pto_date_last_4_weeks,
        daily_pto_logs.max_pto_date_last_4_weeks,
        coalesce(daily_pto_logs.is_on_pto_now = 1, false) as is_on_pto_now,
        coalesce(daily_pto_logs.min_pto_date_last_4_weeks < current_date, false) as was_on_pto_in_past_4_weeks,
        coalesce(daily_pto_logs.max_pto_date_last_4_weeks > current_date, false) as has_pto_in_next_4_weeks


    from hris_employees as he
        left join last_hris_compensation as lhc
            on he.hris_employment_id = lhc.hris_employment_id
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
        left join org_structure as org
            on he.hris_profile_id = org.hris_profile_id
        left join custom_fields as cf
            on he.hris_profile_id = cf.hris_profile_id
        left join bonuses as bonus
            on he.hris_profile_id = bonus.hris_profile_id
        left join commission
            on he.hris_profile_id = commission.hris_profile_id
        left join direct_report_count as drc
            on he.hris_profile_id = drc.manager_hris_profile_id
        left join daily_pto_logs
            on he.work_email = daily_pto_logs.employee_deel_email
        left join countries as co
            on he.country = co.country_code
        left join countries as coc
            on he.contract_country = coc.country_code
    where he.is_primary = true
)

select *
from final
