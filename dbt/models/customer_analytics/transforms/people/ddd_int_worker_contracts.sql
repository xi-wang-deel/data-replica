-- ddd_int_worker_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with contract_custom_fields as (
    select
        contract_id,
        custom_fields
    from {{ ref('ddd_int_custom_fields') }}
    where type = 'contract_id'
),

withdrawal_method_profiles as (

    select distinct
        case
            when pm.client_type in ('CONTRACTOR_V1', 'CLIENT_V1', 'EOR_V1', 'PEO_V1', 'TREASURY_V1', 'HRIS_V1') then pm.client_ref
            when pm.client_type = 'GP_V2' then c.contractor_profile_id
        end as profile_id
    from {{ ref('stg_deel_payments_stream__method') }} as pm
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on pm.client_ref = c.contract_oid

),

payment_cycles as (

    select
        contract_id,
        due_at
    from {{ ref('stg_deel_public_stream__payment_cycle') }}
    where status in ('active', 'overdue', 'awaiting_payment')
    qualify row_number() over (partition by contract_id order by due_at desc) = 1

),

final_payments as (

    select
        contract_id,
        max(remaining_days) as remaining_days_until_final_payment,
        max(final_cycle_start) as final_cycle_start_date,
        max(final_cycle_end) as final_cycle_end_date
    from {{ ref('stg_deel_public_stream__finalpayments_live') }}
    group by 1

),

contracts as (

    select
        c.contract_id,
        c.contract_oid,
        bec.eor_contract_id,
        he.hris_employment_id,
        c.hris_profile_id,
        hp.hris_profile_oid,
        iff(c.contract_type_main = 'eor', bec.employee_profile_id, c.contractor_profile_id) as contractor_profile_id,
        he.user_id,
        he.worker_id,
        emp.employee_number,
        shield_contracts.shield_msa_contract_id,
        coalesce(c.name, he.contract_name) as contract_name,
        coalesce(he.job_title, c.job_title_name) as job_title,
        he.seniority_level,
        he.contract_scope,
        coalesce(he.contract_country, c.country) as contract_country,
        coalesce(he.contract_state, c.state) as contract_state,
        he.payroll_department,
        he.payroll_division,
        he.employee_type,
        c.team_id,
        org.organization_id,
        org.organization_uuid,
        coalesce(shield_contracts.shield_client_legal_entity_id, c.client_legal_entity_id) as client_legal_entity_id,
        c.contract_type,
        c.contract_type_main,
        case
            when c.contract_type_main = 'ic' and shield_contracts.worker_contract_id is not null then 'contractor_of_record'
            when c.contract_type_main = 'ic' then 'independent_contractor'
            when c.contract_type_main = 'hris' then 'hris_direct_employee'
            when c.contract_type_main = 'cmod' then 'hris_independent_contractor'
            when c.contract_type_main = 'gp' then 'global_payroll'
            else c.contract_type_main
        end as contract_category,
        c.status,
        he.worker_status,
        onbt.background_check_status,
        c.pdf,
        c.description,
        he.is_primary as is_primary_employment,
        he.is_hourly_compensation,
        shield_contracts.worker_contract_id is not null as is_shielded,
        wmp.profile_id is not null or onbt.has_performed_withdrawal as has_withdrawal_or_payment_method,
        onbt.has_performed_withdrawal,
        he.compensation_currency,
        he.compensation_scale,
        he.compensation_rate,
        c.termination_notice_days,
        he.annualized_compensation_estimated,
        onbt.number_of_onboarding_reminders_sent,
        fp.remaining_days_until_final_payment,
        he.start_date,
        coalesce(he.start_date, c.effective_date) as first_work_date,
        c.effective_date,
        c.initial_effective_date,
        bec.start_date as eor_start_date,
        ct.termination_end_date,
        coalesce(he.expected_end_date, c.completion_date) as expected_end_date,
        convert_timezone(c.timezone, pc.due_at) as next_payment_due_date,
        fp.final_cycle_start_date,
        fp.final_cycle_end_date,
        -- Nullify actual_end_dates in the future.
        -- Future termination_end_dates will always match with expected_end_dates
        iff(
            coalesce(ct.termination_end_date, he.actual_end_date, c.completed_at) <= current_date,
            coalesce(ct.termination_end_date, he.actual_end_date, c.completed_at),
            null
        ) as actual_end_date,
        case
            when
                coalesce(ct.termination_end_date, he.actual_end_date, c.completed_at) is null -- actual_end_date is null
                and coalesce(he.expected_end_date, c.completion_date) < current_date -- expected_end_date < current_date
                and c.status not in ('cancelled', 'completed', 'user_cancelled', 'rejected')
                then null
            else coalesce(
                ct.termination_end_date, he.actual_end_date, c.completed_at, -- coalesce(actual_end_date,
                he.expected_end_date, c.completion_date
            )                     -- expected_end_date)
        end as end_date,
        onbt.invite_sent_at,
        onbt.first_onboarding_deadline,
        c.created_at,
        p.last_login as last_login_at,
        c.timezone
    from {{ ref('stg_deel_public_stream__contract') }} as c
        left join {{ ref('stg_deel_public_stream__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public_stream__organizations') }} as org
            on teams.organization_id = org.organization_id
        left join {{ ref('stg_deel_public_stream__hris_profiles') }} as hp
            on c.hris_profile_id = hp.hris_profile_id
        left join {{ ref('ddd_int_employment_terms') }} as he
            on
                c.contract_oid = he.contract_oid
                and he.is_active_employment_term
        left join {{ ref('ddd_int_terminations') }} as ct
            on c.contract_id = ct.contract_id
        left join {{ ref('ddd_int_shield_msas') }} as shield_contracts
            on c.contract_id = shield_contracts.worker_contract_id
        left join {{ ref('ddd_int_contract_onboarding_tracker') }} as onbt
            on c.contract_id = onbt.contract_id
        left join {{ ref('stg_deel_public_stream__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join {{ ref('stg_deel_public_stream__eorcontracts') }} as bec
            on c.contract_id = bec.contract_id
        left join withdrawal_method_profiles as wmp
            on c.contractor_profile_id = wmp.profile_id
        left join payment_cycles as pc
            on c.contract_id = pc.contract_id
        left join final_payments as fp
            on c.contract_id = fp.contract_id
        left join {{ ref('stg_deel_employments_stream__employments') }} as emp
            on c.contract_oid = emp.contract_oid
    where c.contract_type_main is not null -- Also removes Employee contracts so as not to double EOR contracts

),

ic_milestones as (

    select
        c.contract_id,
        c.first_work_date,
        c.first_work_date as on_deel_at,
        c.termination_end_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.created_at,
        c.effective_date as onboarding_due_date
    from contracts as c
    where c.contract_type_main = 'ic'

),

eor_milestones as (

    select
        c.contract_id,
        coalesce(
            c.start_date,
            convert_timezone(
                c.timezone,
                es.late_start_date
            ),
            convert_timezone(
                c.timezone,
                coalesce(es.start_date, c.eor_start_date)
            ),
            c.first_work_date
        )::date as actual_start_date,
        actual_start_date as on_deel_at,
        c.termination_end_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.created_at,
        c.first_onboarding_deadline as onboarding_due_date
    from contracts as c
        left join {{ ref('stg_deel_public_stream__eorsow') }} as es
            on
                c.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
    where c.contract_type_main = 'eor'
    qualify row_number() over (partition by c.contract_oid order by es.created_at asc) = 1
),

gp_milestones as (

    select
        c.contract_id,
        c.start_date,
        c.first_work_date,
        min(pe.cycle_start_date) as on_deel_at,
        c.termination_end_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.created_at,
        e.onboarding_due_date
    from contracts as c
        left join {{ ref('stg_deel_employments_stream__employments') }} as e
            on c.contract_oid = e.contract_oid
        left join {{ ref('stg_deel_employments_stream__employment_payroll_events') }} as epe
            on e.employment_id = epe.employment_id
        inner join {{ ref('stg_deel_employments_stream__payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
    where c.contract_type_main = 'gp'
    group by all

),

hris_and_cmod_milestones as (

    select
        contract_id,
        first_work_date,
        created_at as on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        coalesce(initial_effective_date, effective_date) as onboarding_due_date
    from contracts
    where contract_type_main in ('hris', 'cmod')

),

peo_milestones as (

    select
        c.contract_id,
        coalesce(c.first_work_date, peo.peo_start_date) as first_work_date,
        to_timestamp_ntz(peo.prism_active_date) as on_deel_at,
        c.termination_end_date,
        c.expected_end_date,
        coalesce(c.actual_end_date, to_timestamp_ntz(peo.deactivated_at)) as actual_end_date,
        coalesce(c.actual_end_date, to_timestamp_ntz(peo.deactivated_at), c.expected_end_date) as end_date,
        c.created_at,
        c.first_onboarding_deadline as onboarding_due_date
    from contracts as c
        inner join {{ ref('stg_deel_peo_stream__peo_contracts') }} as peo
            on c.contract_id = peo.deel_contract_id
    where c.contract_type_main = 'peo'

),

all_milestones as (

    select
        contract_id,
        first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        onboarding_due_date
    from ic_milestones

    union all

    select
        contract_id,
        actual_start_date as first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        onboarding_due_date
    from eor_milestones

    union all

    select
        contract_id,
        first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        onboarding_due_date
    from gp_milestones

    union all

    select
        contract_id,
        first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        onboarding_due_date
    from hris_and_cmod_milestones

    union all

    select
        contract_id,
        first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        onboarding_due_date
    from peo_milestones

),

final as (
    select
        c.contract_id,
        c.contract_oid,
        c.hris_employment_id,
        c.hris_profile_id,
        c.hris_profile_oid as deel_people_id,
        c.contractor_profile_id,
        c.shield_msa_contract_id,
        le.legal_entity_id as legal_entity_id_internal,
        le.public_id as legal_entity_id,
        c.user_id,
        c.worker_id,
        c.employee_number,
        c.contract_name,
        c.job_title,
        c.seniority_level,
        c.contract_scope,
        c.contract_country as contract_country_code,
        c.contract_state,
        teams.public_id as group_id,
        teams.name as group_name,
        teams.approvers_required,
        c.organization_id,
        c.organization_uuid,
        c.contract_type,
        c.contract_type_main,
        c.contract_category,
        c.status,
        c.worker_status,
        c.background_check_status,
        c.pdf,
        c.description,
        c.payroll_department,
        c.payroll_division,
        c.employee_type,
        c.is_primary_employment,
        c.is_hourly_compensation,
        c.compensation_currency,
        c.compensation_scale,
        c.compensation_rate,
        c.annualized_compensation_estimated,
        c.number_of_onboarding_reminders_sent,
        c.termination_notice_days,
        c.remaining_days_until_final_payment,
        c.status = 'in_progress' and current_date between m.first_work_date and coalesce(m.end_date, current_date) as is_contract_active,
        c.has_withdrawal_or_payment_method,
        c.has_performed_withdrawal,
        m.first_work_date,
        m.on_deel_at,
        m.termination_end_date,
        m.expected_end_date,
        m.actual_end_date,
        m.end_date,
        m.created_at,
        c.invite_sent_at,
        m.onboarding_due_date,
        c.next_payment_due_date,
        c.last_login_at,
        c.final_cycle_start_date,
        c.final_cycle_end_date,
        ccf.custom_fields
    from contracts as c
        left join all_milestones as m
            on c.contract_id = m.contract_id
        left join {{ ref('stg_deel_public_stream__teams') }} as teams
            on c.team_id = teams.team_id
        left join contract_custom_fields as ccf
            on c.contract_id = ccf.contract_id
        left join {{ ref('stg_deel_public_stream__legalentities') }} as le
            on c.client_legal_entity_id = le.legal_entity_id
)

select *
from final
