{{ config(
    materialized = "snapshot",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["daily", "eor"],
    unique_key = 'contract_oid',
    strategy = 'check',
    check_cols = ['salary', 'salary_effective_at', 'benefit_start_date', 'confirmed_benefit_end_date', 'status', 'health_plan_id', 'health_plan', 'health_provider'],
) }}

select
    -- Enrolments
    c.contract_oid,
    ec.health_plan_id,
    ec.employment_country,
    eor.eor_type,
    eor.eor_name,
    org.name as company_name,
    hpro.name as health_provider,
    hp.name as health_plan, 
    coalesce(ec.actual_start_date, c.effective_date) as benefit_start_date,
    iff(ec.end_date < current_date(), coalesce(term.end_date, ec.end_date), term.end_date) as confirmed_benefit_end_date,
    ((c.status in ('in_progress', 'processing_payment'))
        or (c.status in ('completed', 'cancelled', 'user_cancelled')
            and confirmed_benefit_end_date between current_date() - interval '2 week' and confirmed_benefit_end_date
            and confirmed_benefit_end_date is not null)
        )
    as is_insurer_list,
    case
        when c.status in ('in_progress', 'processing_payment') then 'Active'
        when (c.status in ('completed', 'cancelled', 'user_cancelled')
            or confirmed_benefit_end_date <= current_date()) then 'Terminated'
        else 'Inactive'
    end as status,
    -- Personal details
    ec.employee_legal_name,
    p.first_name,
    p.last_name,
    p.birth_date,
    p.street,
    case
        when ec.employment_country = 'CA' then
            insert(replace(replace(upper(p.zip), ' ', ''), 'AB,', ''), 4, 0, ' ')
        else p.zip
    end as zip,
    p.city,
    ec.employee_email,
    p.phone_number,
    ec.job_title,
    coninfo.gender,
    coninfo.mother_last_name as mother_maiden_name,
    ec.employee_personal_id,
    coninfo.social_security,
    ec.employment_type,
    c.currency,
    ec.salary,
    ec.salary_effective_at,

    -- Sterling (Canada)
    coalesce(ec.employment_state, p.residential_province) as working_province,
    coun.name as working_country,
    org.legal_company_name_clean,
    -- Unisure
    ec.health_allowance,
    ec.health_setting_cover_all,
    ec.health_setting_cover_dependents
from 
    {{ ref('fact_eor_contracts') }} ec
    left join {{ ref('dim_eors') }} eor 
        on ec.eor_id = eor.eor_id
    left join {{ ref('fact_contracts') }} c
        on ec.contract_id = c.contract_id
    left join {{ ref('fact_contracts') }} empc
        on ec.employee_contract_id = empc.contract_id
    left join {{ ref('dim_profile') }} p
        on ec.employee_profile_id = p.profile_id
    left join {{ ref('dim_organization') }} org
        on c.organization_id = org.organization_id
    left join {{ ref('dim_health_plan') }} hp
        on ec.health_plan_id = hp.health_plan_id
    left join {{ ref('dim_health_plan_groups') }} hpg
        on hp.health_plan_group_id = hpg.health_plan_group_id
    left join {{ ref('dim_health_provider') }} hpro
        on hpg.health_provider_id = hpro.health_provider_id
    left join {{ ref('fact_eor_terminations') }} term
        on ec.eor_contract_id = term.eor_contract_id
        and term.status != 'CANCELLED'
    left join {{ ref('dim_employee_contract_additional_info') }} coninfo
        on empc.contract_id = coninfo.employee_contract_id
    left join {{ ref('dim_country') }} coun
        on ec.employment_country = coun.alpha_2
    left join {{ ref('dim_country') }} rescoun
        on ec.employment_country = rescoun.alpha_2
where 
    c.client_signed_at is not null
    and c.contractor_signed_at is not null
    and empc.client_signed_at is not null
    and empc.contractor_signed_at is not null
