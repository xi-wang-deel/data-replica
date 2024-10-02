--int_contract_milestone_dates.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with all_contracts as (
    select
        c.contract_id,
        c.contract_oid,
        et.organization_id,
        c.contract_type_group,
        c.contract_type_main,
        c.status,
        c.contractor_signed_at as worker_signed_at,
        c.client_signed_at,
        c.completion_date,
        c.completed_at,
        c.timezone,
        c.created_at,
        coalesce(et.start_date, c.effective_date) as first_work_date, -- Coalesce in case Employment Terms aren't available
        coalesce(et.expected_end_date, c.completion_date) as expected_end_date,
        coalesce(ct.termination_end_date, et.actual_end_date, c.completed_at) as actual_end_date,
        coalesce(
            ct.termination_end_date, et.actual_end_date, c.completed_at, -- Logic for actual_end_date
            et.expected_end_date, c.completion_date) -- Logic for expected_end_date
            as end_date,
        inv.worker_invited_at as invitation_date,
        onb.sign_up_completed_at as sign_up_date,
        onb.additional_details_completed_at as additional_docs_submitted_date,
        onb.compliance_docs_completed_at as compliance_docs_submitted_date,
        onb.bank_details_completed_at as bank_details_completed_date,
        onb.sign_your_agreement_completed_at, -- Used for GP later on
        coalesce(ct.hris_termination_last_date_of_work, null) as last_work_date
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_employment_terms') }} as et
            on
                c.contract_id = et.contract_id
                and et.is_active_employment_term
        left join {{ ref('int_contract_terminations') }} as ct
            on c.contract_id = ct.contract_id
        left join {{ ref('int_contract_email_invitations') }} as inv
            on c.contract_id = inv.contract_id
        left join {{ ref('int_contract_onboarding_steps') }} as onb
            on c.contract_id = onb.contract_id
),

status_timestamps as (
    select
        contract_id,
        min(case when status = 'onboarded' then status_updated_at end) as status_onboarded_at
    from {{ ref('int_contract_statuses_history') }}
    group by 1
),

-- For GP, use the date that client uploaded the signed MSA file as a proxy for client_signed_at
gp_client_signed_at as (

    select
        c.contract_id,
        f.created_at as client_signed_at
    from all_contracts as c
        left join {{ ref('stg_deel_public__files') }} as f
            on
                lower(f.public_file_key) like 'msa/%'
                and regexp_substr(f.public_file_key, 'msa/([0-9]+)_msa.pdf', 1, 1, 'e', 1) = c.organization_id
    where c.contract_type_main = 'gp'

),

ic_activation_deactivation as (
    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        greatest(client_signed_at, worker_signed_at) as activated_at, -- latest date when both signatures are completed
        completed_at as deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        iff(completed_at is null and client_signed_at is not null and worker_signed_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type_main = 'ic'
        -- the above contracts can be shielded or not-shielded, we are not making that separation at this point
),


-- Full Outer Join in case contracts are missing from either EOR or Contracts data sources.
-- Contracts should not be missing in theory, but this acts as a safeguard.
-- note that this model doesn't exclude the internal deel eors. To exclude them, use is_internal = false in fact_contracts
eor_activation_deactivation as (
    select
        c.contract_oid,
        coalesce(c.contract_id, bec.contract_id) as contract_id,
        c.contract_type_group,
        c.contract_type_main,
        to_timestamp_ntz(least_ignore_nulls(bec.created_at, c.created_at, empc.created_at)) as created_at,
        -- For start date, coalesce: Start Date on Employment Terms, Late Start Date on SOW, and Raw Start Date on SOW
        coalesce(
            et.start_date,
            convert_timezone(
                c.timezone,
                es.late_start_date
            ),
            convert_timezone(
                c.timezone,
                coalesce(es.start_date, bec.start_date)
            ),
            c.first_work_date
        )::date as actual_start_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.last_work_date,
        -- for partner eors take actual_start_date and for the rest take the Deel countersignature date
        case
            when
                eors.is_affiliate = false
                and eors.is_deel = false
                and (actual_start_date < coalesce(c.completion_date, c.completed_at) or coalesce(c.completion_date, c.completed_at) is null)
                and c.client_signed_at is not null
                and c.worker_signed_at is not null
                then to_timestamp_ntz(actual_start_date)
            when eors.is_affiliate = true or eors.is_deel = true
                then empc.client_signed_at
        end as activated_at,
        -- for partner eors take completion_date or completed_at and for the rest take the completion_date
        case
            when
                eors.is_affiliate = false
                and eors.is_deel = false
                and (actual_start_date < coalesce(c.completion_date, c.completed_at) or coalesce(c.completion_date, c.completed_at) is null)
                and c.client_signed_at is not null
                and c.worker_signed_at is not null
                and coalesce(c.completion_date, c.completed_at) <= current_timestamp()
                then coalesce(c.completion_date, c.completed_at)
            when
                c.completion_date <= current_timestamp()
                and (eors.is_affiliate = true or eors.is_deel = true)
                then c.completion_date
        end as deactivated_at,
        empc.worker_signed_at,
        c.client_signed_at,
        c.invitation_date,
        c.sign_up_date,
        c.additional_docs_submitted_date,
        c.compliance_docs_submitted_date,
        c.bank_details_completed_date,
        iff(c.status = 'in_progress', true, false) as is_active_now
    from {{ ref('stg_deel_public__eor_contracts') }} as bec
        full outer join all_contracts as c
            on bec.contract_id = c.contract_id
        left join all_contracts as empc
            on bec.employee_contract_id = empc.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} as eors
            on bec.eor_id = eors.eor_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                bec.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('int_employment_terms') }} as et
            on
                bec.contract_id = et.contract_id
                and et.is_active_employment_term
    where
        c.contract_type_main = 'eor'
),

hris_activation_deactivation as (
    select
        c.contract_oid,
        c.contract_id,
        c.contract_type_group,
        c.contract_type_main,
        c.created_at,
        c.first_work_date,
        c.last_work_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.created_at as activated_at, -- activation date when contract is loaded to the HR platform
        to_timestamp_ntz(case when c.completed_at <= current_timestamp() then c.completed_at end) as deactivated_at,
        c.worker_signed_at,
        c.client_signed_at,
        c.invitation_date,
        c.sign_up_date,
        c.additional_docs_submitted_date,
        c.compliance_docs_submitted_date,
        c.bank_details_completed_date,
        iff((c.completed_at is null or c.completed_at > current_timestamp()) and c.created_at is not null, true, false) as is_active_now
    from all_contracts as c
    where
        c.contract_type_main = 'hris'
),

cmod_activation_deactivation as (
    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at as activated_at, -- activation date when contract is loaded to the HR platform
        to_timestamp_ntz(case when completed_at <= current_timestamp() then completed_at end) as deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        iff((completed_at is null or completed_at > current_timestamp()) and created_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type_main = 'cmod'
),

gp_activation_deactivation as (
    select
        coalesce(gp.contract_oid, c.contract_oid) as contract_oid,
        coalesce(gp.contract_id, c.contract_id) as contract_id,
        c.contract_type_group,
        c.contract_type_main,
        c.created_at,
        c.first_work_date,
        c.last_work_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        to_timestamp_ntz(gp.first_cycle_start_date) as activated_at, -- activation date based on deel starts doing payroll
        to_timestamp_ntz(gp.last_cycle_end_date) as deactivated_at, -- deactivation date based on deel stops doing payroll
        -- Coalesce worker_signed_at date because either source may be null due to data capture issues. In theory, both have the same value.
        to_timestamp_ntz(coalesce(c.sign_your_agreement_completed_at, c.worker_signed_at)) as worker_signed_at,
        to_timestamp_ntz(gpcsa.client_signed_at) as client_signed_at,
        c.invitation_date,
        c.sign_up_date,
        c.additional_docs_submitted_date,
        c.compliance_docs_submitted_date,
        c.bank_details_completed_date,
        iff(current_timestamp() between gp.first_cycle_start_date and gp.last_cycle_end_date, true, false) as is_active_now
    from {{ ref('int_deel_employment_enriched') }} as gp
        full outer join all_contracts as c
            on gp.contract_oid = c.contract_oid
        left join gp_client_signed_at as gpcsa
            on c.contract_id = gpcsa.contract_id
    where
        c.contract_type_main = 'gp'
),

-- Full Outer Join in case contracts are missing from either PEO or Contracts data sources.
-- There are 19 cases of missing PEO contracts from Oct 2023.
-- Contracts should not be missing in theory since then, but this acts as a safeguard.
peo_activation_deactivation as (
    select
        coalesce(c.contract_oid, peo.deel_contract_oid) as contract_oid,
        coalesce(c.contract_id, peo.deel_contract_id) as contract_id,
        c.contract_type_group,
        c.contract_type_main,
        to_timestamp_ntz(least_ignore_nulls(peo.created_at, c.created_at)) as created_at,
        coalesce(c.first_work_date, peo.peo_start_date) as first_work_date,
        c.last_work_date,
        c.expected_end_date,
        coalesce(c.actual_end_date, to_timestamp_ntz(peo.deactivated_at)) as peo_actual_end_date,
        coalesce(peo_actual_end_date, c.expected_end_date) as end_date,
        to_timestamp_ntz(peo.activated_at) as activated_at,
        to_timestamp_ntz(peo.deactivated_at) as deactivated_at,
        to_timestamp_ntz(st.status_onboarded_at) as worker_signed_at,
        c.client_signed_at,
        c.invitation_date,
        c.sign_up_date,
        c.additional_docs_submitted_date,
        c.compliance_docs_submitted_date,
        c.bank_details_completed_date,
        iff(peo.deactivated_at is null and peo.activated_at < current_timestamp, true, false) as is_active_now
    from {{ ref('stg_deel_peo__peo_contracts') }} as peo
        full outer join all_contracts as c
            on peo.deel_contract_oid = c.contract_oid
        left join status_timestamps as st
            on peo.deel_contract_id = st.contract_id
    where
        c.contract_type_main = 'peo'
),

final as (

    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        is_active_now
    from ic_activation_deactivation

    union all

    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        actual_start_date as first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        is_active_now
    from eor_activation_deactivation

    union all

    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        is_active_now
    from hris_activation_deactivation

    union all

    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        is_active_now
    from cmod_activation_deactivation

    union all

    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        is_active_now
    from gp_activation_deactivation

    union all

    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at,
        first_work_date,
        last_work_date,
        expected_end_date,
        peo_actual_end_date as actual_end_date,
        end_date,
        activated_at,
        deactivated_at,
        worker_signed_at,
        client_signed_at,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        is_active_now
    from peo_activation_deactivation

)

select *
from final
